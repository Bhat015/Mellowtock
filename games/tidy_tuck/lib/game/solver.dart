import 'dart:math' as math;
import 'dart:typed_data';

import 'items.dart';
import 'level.dart';

class SolveResult {
  const SolveResult({
    required this.solutions,
    required this.nodes,
    required this.aborted,
    this.first,
  });
  final int solutions;
  final int nodes;
  final bool aborted;
  final List<Placement>? first;
  bool get solvable => solutions > 0;
}

class _Cand {
  _Cand(this.cells, this.x, this.y, this.rot);
  final Int32List cells;
  final int x, y, rot;
}

class _Type {
  _Type(this.kind, this.ids, this.pairId);
  final String kind;
  final List<String> ids;
  final String? pairId; // non-null only for paired (unique) pieces
  int left = 0;
  late List<List<_Cand>> byMin; // indexed by minimum cell index
}

/// Exact-cover search with the "fill the first empty square" strategy.
/// Any placement covering the first empty square must start there, so
/// candidates are indexed by their first cell, which keeps the search tiny.
class Solver {
  Solver(this.level, {Map<String, Placement> pinned = const {}}) : _pinned = pinned;

  final Level level;
  final Map<String, Placement> _pinned;

  late int _w, _n;
  late Uint8List _occ;
  late Int32List _zone;
  final List<_Type> _types = [];
  final List<(_Type, _Cand)> _stack = [];
  final Map<String, Int32List> _pinnedCells = {};
  final Map<String, String> _partner = {};
  final Map<String, Int32List> _placedCells = {};
  int _nodes = 0;
  int _found = 0;
  int _limit = 1;
  int _nodeLimit = 1 << 30;
  bool _aborted = false;
  List<Placement>? _first;

  SolveResult solve({int limit = 1, int nodeLimit = 4000000}) {
    _limit = limit;
    _nodeLimit = nodeLimit;
    if (!_setup()) {
      return const SolveResult(solutions: 0, nodes: 0, aborted: false);
    }
    _search(0);
    return SolveResult(solutions: _found, nodes: _nodes, aborted: _aborted, first: _first);
  }

  bool _setup() {
    final lv = level;
    _w = lv.width;
    _n = lv.width * lv.height;
    _occ = Uint8List(_n);
    _zone = Int32List(_n);
    for (var y = 0; y < lv.height; y++) {
      for (var x = 0; x < lv.width; x++) {
        final i = y * _w + x;
        if (!lv.isOpen(x, y)) _occ[i] = 1;
        _zone[i] = lv.zoneAt(x, y);
      }
    }
    for (final f in lv.fixed) {
      for (final c in f.cells) {
        _occ[c.y * _w + c.x] = 1;
      }
    }
    for (final p in lv.pieces) {
      if (p.pair != null) _partner[p.id] = p.pair!;
    }
    for (final pin in _pinned.values) {
      final def = lv.piece(pin.pieceId);
      final cells = pin.cellsFor(def.kind);
      final list = Int32List(cells.length);
      for (var k = 0; k < cells.length; k++) {
        final c = cells[k];
        if (!lv.isOpen(c.x, c.y)) return false;
        final i = c.y * _w + c.x;
        if (_occ[i] != 0) return false;
        if (lv.hasZones && def.zone != 0 && _zone[i] != def.zone) return false;
        _occ[i] = 1;
        list[k] = i;
      }
      _pinnedCells[pin.pieceId] = list;
      _placedCells[pin.pieceId] = list;
    }
    // Pinned pairs must already touch if both are pinned.
    for (final id in _pinnedCells.keys) {
      final other = _partner[id];
      if (other != null && _pinnedCells.containsKey(other) && !_adjacent(_pinnedCells[id]!, _pinnedCells[other]!)) {
        return false;
      }
    }
    // Group interchangeable free pieces.
    final groups = <String, _Type>{};
    for (final p in lv.pieces) {
      if (_pinned.containsKey(p.id)) continue;
      if (p.pair != null) {
        final t = _Type(p.kind, [p.id], p.id)..left = 1;
        _types.add(t);
        groups['pair:${p.id}'] = t;
        continue;
      }
      final key = '${shapeClassKey(p.kind)}|${p.zone}';
      final t = groups.putIfAbsent(key, () {
        final nt = _Type(p.kind, [], null);
        _types.add(nt);
        return nt;
      });
      t.ids.add(p.id);
      t.left++;
    }
    // Biggest first tends to fail faster.
    _types.sort((a, b) => shapeOf(b.kind).size.compareTo(shapeOf(a.kind).size));
    final cover = Uint8List(_n);
    for (final t in _types) {
      t.byMin = List.generate(_n, (_) => <_Cand>[]);
      final item = itemById[t.kind]!;
      final ori = orientationsOf(t.kind);
      final zone = lv.pieces.firstWhere((p) => p.id == t.ids.first).zone;
      final rots = item.upright ? const [0] : ori.unique;
      for (final r in rots) {
        final s = ori[r];
        for (var y = 0; y + s.height <= lv.height; y++) {
          for (var x = 0; x + s.width <= lv.width; x++) {
            final cells = Int32List(s.size);
            var ok = true;
            var minI = 1 << 30;
            for (var k = 0; k < s.size; k++) {
              final c = s.cells[k];
              final i = (c.y + y) * _w + (c.x + x);
              if (_occ[i] != 0 || (lv.hasZones && zone != 0 && _zone[i] != zone)) {
                ok = false;
                break;
              }
              cells[k] = i;
              if (i < minI) minI = i;
            }
            if (!ok) continue;
            t.byMin[minI].add(_Cand(cells, x, y, r));
            for (final i in cells) {
              cover[i] = 1;
            }
          }
        }
      }
    }
    // Every free square must be coverable by something.
    var free = 0, area = 0;
    for (var i = 0; i < _n; i++) {
      if (_occ[i] == 0) {
        free++;
        if (cover[i] == 0) return false;
      }
    }
    for (final t in _types) {
      area += shapeOf(t.kind).size * t.left;
    }
    return free == area;
  }

  bool _adjacent(Int32List a, Int32List b) {
    for (final i in a) {
      final x = i % _w;
      for (final j in b) {
        final d = (i - j).abs();
        if (d == _w) return true;
        if (d == 1 && (j % _w - x).abs() == 1) return true;
      }
    }
    return false;
  }

  void _search(int from) {
    if (_found >= _limit || _aborted) return;
    var c = from;
    while (c < _n && _occ[c] != 0) {
      c++;
    }
    if (c >= _n) {
      _found++;
      _first ??= _collect();
      return;
    }
    for (final t in _types) {
      if (t.left == 0) continue;
      for (final cand in t.byMin[c]) {
        var ok = true;
        for (final i in cand.cells) {
          if (_occ[i] != 0) {
            ok = false;
            break;
          }
        }
        if (!ok) continue;
        if (t.pairId != null) {
          final other = _partner[t.pairId!];
          final otherCells = other == null ? null : _placedCells[other];
          if (otherCells != null && !_adjacent(cand.cells, otherCells)) continue;
        }
        if (++_nodes > _nodeLimit) {
          _aborted = true;
          return;
        }
        for (final i in cand.cells) {
          _occ[i] = 1;
        }
        t.left--;
        if (t.pairId != null) _placedCells[t.pairId!] = cand.cells;
        _stack.add((t, cand));
        _search(c + 1);
        _stack.removeLast();
        if (t.pairId != null) _placedCells.remove(t.pairId!);
        t.left++;
        for (final i in cand.cells) {
          _occ[i] = 0;
        }
        if (_found >= _limit || _aborted) return;
      }
    }
  }

  List<Placement> _collect() {
    final used = <_Type, int>{};
    final out = <Placement>[..._pinned.values];
    for (final (t, cand) in _stack) {
      final k = used.update(t, (v) => v + 1, ifAbsent: () => 0);
      final id = t.ids[k];
      out.add(Placement(id, cand.x, cand.y, rotationMatching(level.piece(id).kind, t.kind, cand.rot)));
    }
    return out;
  }
}

/// The rotation of [kind] whose footprint equals [otherKind] at [otherRot].
int rotationMatching(String kind, String otherKind, int otherRot) {
  if (kind == otherKind) return otherRot;
  final target = orientationsOf(otherKind)[otherRot].key;
  final ori = orientationsOf(kind);
  for (var r = 0; r < 4; r++) {
    if (ori[r].key == target) return r;
  }
  return otherRot;
}

/// Items that are interchangeable for the puzzle (same footprints, same
/// turning freedom) share a key, so the solver never counts swaps of, say,
/// a spoon and a fork as different solutions.
String shapeClassKey(String kind) {
  final item = itemById[kind]!;
  final ori = orientationsOf(kind);
  if (item.upright) return 'U:${ori[0].key}';
  final keys = [for (final r in ori.unique) ori[r].key]..sort();
  return 'R:${keys.first}';
}

/// Difficulty estimate. Grows with item count and search effort; many
/// alternative solutions make a box friendlier.
double difficultyScore(Level level, SolveResult r) {
  final pieces = level.pieces.length;
  final perSolution = r.nodes / math.max(1, r.solutions);
  final effort = math.log(perSolution + 1) / math.ln2;
  final easeFromChoice = math.log(r.solutions + 1) / math.ln2;
  return pieces * 0.9 + effort * 1.3 - easeFromChoice * 0.8;
}
