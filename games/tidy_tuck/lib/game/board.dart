import 'items.dart';
import 'level.dart';
import 'shapes.dart';

enum TurnOutcome { turnedInTray, turnedInBox, poppedOut, upright }

/// Immutable-ish snapshot used for undo and saving drafts.
class BoardSnapshot {
  const BoardSnapshot(this.placed, this.rotations, {this.usedHint = false});
  final Map<String, Placement> placed;
  final Map<String, int> rotations;

  /// Attempt metadata retained with drafts. Old snapshots predate this field.
  final bool usedHint;

  Map<String, Object> toJson() => {
    'placed': [for (final p in placed.values) p.toJson()],
    'rot': rotations,
    'used_hint': usedHint,
  };

  static BoardSnapshot? fromJson(Map<String, dynamic>? j) {
    if (j == null) return null;
    try {
      return BoardSnapshot(
        {
          for (final p in (j['placed'] as List))
            (p as List)[0] as String: Placement.fromJson(p),
        },
        (j['rot'] as Map).map((k, v) => MapEntry(k as String, v as int)),
        usedHint: (j['used_hint'] as bool?) ?? false,
      );
    } catch (_) {
      return null;
    }
  }
}

/// The rules of a box. Pure Dart: no Flutter, fully unit-testable.
class BoardState {
  BoardState(this.level, {BoardSnapshot? from})
    : _grid = List<String?>.filled(level.width * level.height, null) {
    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        if (!level.isOpen(x, y)) _grid[_i(x, y)] = '#';
      }
    }
    for (final f in level.fixed) {
      for (final c in f.cells) {
        _grid[_i(c.x, c.y)] = '#';
      }
    }
    for (final p in level.pieces) {
      _rot[p.id] = p.upright ? 0 : p.startRot % 4;
    }
    if (from != null) restore(from);
  }

  final Level level;
  final List<String?> _grid;
  final Map<String, Placement> _placed = {};
  final Map<String, int> _rot = {};

  int _i(int x, int y) => y * level.width + x;

  Map<String, Placement> get placed => Map.unmodifiable(_placed);
  int rotationOf(String id) => _rot[id] ?? 0;
  bool isPlaced(String id) => _placed.containsKey(id);
  Placement? placementOf(String id) => _placed[id];
  Iterable<PieceDef> get trayPieces =>
      level.pieces.where((p) => !_placed.containsKey(p.id));

  /// Who occupies a square: a piece id, '#' for walls/fixed, or null if empty.
  String? occupant(int x, int y) =>
      (x < 0 || y < 0 || x >= level.width || y >= level.height)
      ? '#'
      : _grid[_i(x, y)];

  BoardSnapshot snapshot() => BoardSnapshot(Map.of(_placed), Map.of(_rot));

  void restore(BoardSnapshot s) {
    for (final id in _placed.keys.toList()) {
      _clear(id);
    }
    _placed.clear();
    for (final e in s.rotations.entries) {
      final piece = level.pieces.where((p) => p.id == e.key);
      if (piece.isEmpty) continue;
      _rot[e.key] = piece.first.upright ? 0 : e.value % 4;
    }
    for (final p in s.placed.values) {
      if (level.pieces.any((d) => d.id == p.pieceId) &&
          fits(p.pieceId, p.x, p.y, rot: p.rot)) {
        _rot[p.pieceId] = p.rot;
        _set(Placement(p.pieceId, p.x, p.y, p.rot));
      }
    }
  }

  List<Cell> cellsAt(String id, int x, int y, int rot) {
    final kind = level.piece(id).kind;
    return Placement(id, x, y, rot).cellsFor(kind);
  }

  /// Can [id] sit with its footprint's top-left at (x, y)?
  bool fits(String id, int x, int y, {int? rot}) {
    final def = level.piece(id);
    final r = rot ?? rotationOf(id);
    if (def.upright && r != 0) return false;
    for (final c in cellsAt(id, x, y, r)) {
      if (!level.isOpen(c.x, c.y)) return false;
      final who = _grid[_i(c.x, c.y)];
      if (who != null && who != id) return false;
      if (level.hasZones &&
          def.zone != 0 &&
          level.zoneAt(c.x, c.y) != def.zone) {
        return false;
      }
    }
    return true;
  }

  bool place(String id, int x, int y) {
    final r = rotationOf(id);
    if (!fits(id, x, y, rot: r)) return false;
    _clear(id);
    _set(Placement(id, x, y, r));
    return true;
  }

  void remove(String id) => _clear(id);

  void removeAll() {
    for (final id in _placed.keys.toList()) {
      _clear(id);
    }
  }

  /// Quarter-turn clockwise. In the box it keeps roughly the same centre and
  /// nudges by one square if needed; otherwise the item hops back to the tray.
  TurnOutcome turn(String id) {
    final def = level.piece(id);
    if (def.upright) return TurnOutcome.upright;
    final newRot = (rotationOf(id) + 1) % 4;
    final current = _placed[id];
    if (current == null) {
      _rot[id] = newRot;
      return TurnOutcome.turnedInTray;
    }
    final kind = def.kind;
    final oldShape = orientationsOf(kind)[current.rot];
    final newShape = orientationsOf(kind)[newRot];
    final cx = current.x + oldShape.width / 2;
    final cy = current.y + oldShape.height / 2;
    final bx = (cx - newShape.width / 2).round();
    final by = (cy - newShape.height / 2).round();
    const nudges = [
      (0, 0),
      (-1, 0),
      (1, 0),
      (0, -1),
      (0, 1),
      (-1, -1),
      (1, -1),
      (-1, 1),
      (1, 1),
    ];
    for (final (dx, dy) in nudges) {
      if (fits(id, bx + dx, by + dy, rot: newRot)) {
        _clear(id);
        _rot[id] = newRot;
        _set(Placement(id, bx + dx, by + dy, newRot));
        return TurnOutcome.turnedInBox;
      }
    }
    _clear(id);
    _rot[id] = newRot;
    return TurnOutcome.poppedOut;
  }

  /// Set rotation directly (used by hints and restoring).
  void setRotation(String id, int rot) {
    if (level.piece(id).upright) return;
    if (_placed.containsKey(id)) return;
    _rot[id] = rot % 4;
  }

  bool get allPlaced => _placed.length == level.pieces.length;

  bool touching(String a, String b) {
    final pa = _placed[a], pb = _placed[b];
    if (pa == null || pb == null) return false;
    final cb = cellsAt(b, pb.x, pb.y, pb.rot).toSet();
    for (final c in cellsAt(a, pa.x, pa.y, pa.rot)) {
      for (final n in [
        Cell(c.x + 1, c.y),
        Cell(c.x - 1, c.y),
        Cell(c.x, c.y + 1),
        Cell(c.x, c.y - 1),
      ]) {
        if (cb.contains(n)) return true;
      }
    }
    return false;
  }

  /// Pairs as (a, b) piece ids, each listed once.
  List<(String, String)> get pairs {
    final out = <(String, String)>[];
    for (final p in level.pieces) {
      final other = p.pair;
      if (other != null && p.id.compareTo(other) < 0) out.add((p.id, other));
    }
    return out;
  }

  List<(String, String)> get unmetPairs => [
    for (final pr in pairs)
      if (!touching(pr.$1, pr.$2)) pr,
  ];

  bool get complete => allPlaced && unmetPairs.isEmpty;

  void _set(Placement p) {
    _placed[p.pieceId] = p;
    for (final c in cellsAt(p.pieceId, p.x, p.y, p.rot)) {
      _grid[_i(c.x, c.y)] = p.pieceId;
    }
  }

  void _clear(String id) {
    final p = _placed.remove(id);
    if (p == null) return;
    for (final c in cellsAt(id, p.x, p.y, p.rot)) {
      if (_grid[_i(c.x, c.y)] == id) _grid[_i(c.x, c.y)] = null;
    }
  }
}
