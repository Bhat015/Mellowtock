import 'items.dart';
import 'shapes.dart';

/// Where an item sits: (x, y) is the top-left of its rotated footprint.
class Placement {
  const Placement(this.pieceId, this.x, this.y, this.rot);
  final String pieceId;
  final int x;
  final int y;
  final int rot;

  List<Cell> cellsFor(String kindId) => [
    for (final c in orientationsOf(kindId)[rot].cells) Cell(c.x + x, c.y + y),
  ];

  Placement copyWith({int? x, int? y, int? rot}) =>
      Placement(pieceId, x ?? this.x, y ?? this.y, rot ?? this.rot);

  List<Object> toJson() => [pieceId, x, y, rot];
  factory Placement.fromJson(List<dynamic> j) =>
      Placement(j[0] as String, j[1] as int, j[2] as int, j[3] as int);

  @override
  bool operator ==(Object other) =>
      other is Placement &&
      other.pieceId == pieceId &&
      other.x == x &&
      other.y == y &&
      other.rot == rot;

  @override
  int get hashCode => Object.hash(pieceId, x, y, rot);

  @override
  String toString() => '$pieceId@($x,$y)r$rot';
}

/// A movable item in a level.
class PieceDef {
  const PieceDef(this.id, this.kind, {this.startRot = 0, this.zone = 0, this.pair});
  final String id;
  final String kind;
  final int startRot;

  /// Compartment colour this item must sit on (0 = no compartment rule).
  final int zone;

  /// Id of the piece this one must touch, if any.
  final String? pair;

  ItemKind get item => itemById[kind]!;
  bool get upright => item.upright;

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    if (startRot != 0) 'r': startRot,
    if (zone != 0) 'z': zone,
    if (pair != null) 'pair': pair,
  };
  factory PieceDef.fromJson(Map<String, dynamic> j) => PieceDef(
    j['id'] as String,
    j['kind'] as String,
    startRot: (j['r'] as int?) ?? 0,
    zone: (j['z'] as int?) ?? 0,
    pair: j['pair'] as String?,
  );
}

/// An item glued in place: part of the box, never movable.
class FixedDef {
  const FixedDef(this.kind, this.x, this.y, this.rot);
  final String kind;
  final int x;
  final int y;
  final int rot;

  List<Cell> get cells => Placement('', x, y, rot).cellsFor(kind);

  List<Object> toJson() => [kind, x, y, rot];
  factory FixedDef.fromJson(List<dynamic> j) =>
      FixedDef(j[0] as String, j[1] as int, j[2] as int, j[3] as int);
}

class LevelStats {
  const LevelStats({required this.solutions, required this.nodes, required this.score});
  final int solutions; // capped count
  final int nodes; // solver search steps
  final double score; // difficulty estimate
  Map<String, Object> toJson() => {'solutions': solutions, 'nodes': nodes, 'score': score};
  factory LevelStats.fromJson(Map<String, dynamic> j) => LevelStats(
    solutions: j['solutions'] as int,
    nodes: j['nodes'] as int,
    score: (j['score'] as num).toDouble(),
  );
}

/// Mask characters: '.' open square, 'x' built-in divider, ' ' not part of the box.
class Level {
  Level({
    required this.id,
    required this.room,
    required this.number,
    required this.mask,
    this.zones,
    required this.pieces,
    this.fixed = const [],
    required this.solution,
    this.stats,
    this.teach,
  }) : width = mask.first.length,
       height = mask.length {
    for (final row in mask) {
      if (row.length != width) throw FormatException('Ragged mask in $id');
    }
  }

  final String id;

  /// Room index 0..7, or -1 for a daily box.
  final int room;
  final int number;
  final List<String> mask;
  final List<String>? zones;
  final List<PieceDef> pieces;
  final List<FixedDef> fixed;
  final List<Placement> solution;
  final LevelStats? stats;

  /// Optional teaching card key ("turn", "fixed", "upright", "shapes", "pairs", "zones").
  final String? teach;
  final int width;
  final int height;

  bool inBox(int x, int y) =>
      x >= 0 && y >= 0 && x < width && y < height && mask[y][x] != ' ';
  bool isOpen(int x, int y) => inBox(x, y) && mask[y][x] == '.';
  bool isDivider(int x, int y) => inBox(x, y) && mask[y][x] == 'x';
  int zoneAt(int x, int y) {
    final z = zones;
    if (z == null || !inBox(x, y)) return 0;
    return z[y].codeUnitAt(x) - 48;
  }

  bool get hasZones => zones != null;
  int get openCells {
    var n = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (isOpen(x, y)) n++;
      }
    }
    return n;
  }

  PieceDef piece(String id) => pieces.firstWhere((p) => p.id == id);

  Map<String, Object?> toJson() => {
    'id': id,
    'room': room,
    'n': number,
    'mask': mask,
    if (zones != null) 'zones': zones,
    'pieces': [for (final p in pieces) p.toJson()],
    if (fixed.isNotEmpty) 'fixed': [for (final f in fixed) f.toJson()],
    'solution': [for (final s in solution) s.toJson()],
    if (stats != null) 'stats': stats!.toJson(),
    if (teach != null) 'teach': teach,
  };

  factory Level.fromJson(Map<String, dynamic> j) => Level(
    id: j['id'] as String,
    room: j['room'] as int,
    number: j['n'] as int,
    mask: (j['mask'] as List).cast<String>(),
    zones: (j['zones'] as List?)?.cast<String>(),
    pieces: [
      for (final p in j['pieces'] as List) PieceDef.fromJson(p as Map<String, dynamic>),
    ],
    fixed: [for (final f in (j['fixed'] as List?) ?? const []) FixedDef.fromJson(f as List)],
    solution: [for (final s in j['solution'] as List) Placement.fromJson(s as List)],
    stats: j['stats'] == null ? null : LevelStats.fromJson(j['stats'] as Map<String, dynamic>),
    teach: j['teach'] as String?,
  );
}
