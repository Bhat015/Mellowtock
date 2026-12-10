/// Grid geometry shared by items, boxes, the solver and the renderer.
/// Rotation index r means r quarter-turns clockwise (0..3). Mirror flips
/// never happen, so a left sock and a right sock are different shapes.
class Cell {
  const Cell(this.x, this.y);
  final int x;
  final int y;

  Cell operator +(Cell other) => Cell(x + other.x, y + other.y);

  @override
  bool operator ==(Object other) =>
      other is Cell && other.x == x && other.y == y;

  @override
  int get hashCode => x * 7919 + y;

  @override
  String toString() => '($x,$y)';
}

class Shape {
  Shape._(this.cells, this.width, this.height);

  /// Normalised cells (min x and min y are 0), sorted in reading order.
  final List<Cell> cells;
  final int width;
  final int height;

  int get size => cells.length;

  factory Shape.fromCells(Iterable<Cell> input) {
    final list = input.toList();
    if (list.isEmpty) throw ArgumentError('A shape needs at least one cell.');
    var minX = list.first.x, minY = list.first.y, maxX = minX, maxY = minY;
    for (final c in list) {
      if (c.x < minX) minX = c.x;
      if (c.y < minY) minY = c.y;
      if (c.x > maxX) maxX = c.x;
      if (c.y > maxY) maxY = c.y;
    }
    final normal = {for (final c in list) Cell(c.x - minX, c.y - minY)}.toList()
      ..sort((a, b) => a.y != b.y ? a.y - b.y : a.x - b.x);
    return Shape._(List.unmodifiable(normal), maxX - minX + 1, maxY - minY + 1);
  }

  /// Rows use '#' for a covered square and '.' for empty.
  factory Shape.parse(List<String> rows) {
    final cells = <Cell>[];
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] == '#') cells.add(Cell(x, y));
      }
    }
    return Shape.fromCells(cells);
  }

  /// One quarter-turn clockwise: (x, y) -> (height - 1 - y, x).
  Shape rotatedOnce() =>
      Shape.fromCells(cells.map((c) => Cell(height - 1 - c.y, c.x)));

  Shape rotated(int quarterTurns) {
    var s = this;
    for (var i = 0; i < quarterTurns % 4; i++) {
      s = s.rotatedOnce();
    }
    return s;
  }

  /// A stable key: equal keys mean identical footprints.
  String get key => cells.map((c) => '${c.x}.${c.y}').join('|');

  bool contains(Cell c) => cells.contains(c);

  @override
  bool operator ==(Object other) => other is Shape && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// The four orientations of a base shape, with duplicates identified so the
/// solver does not explore symmetric copies twice.
class Orientations {
  Orientations(Shape base)
    : all = List.unmodifiable([for (var r = 0; r < 4; r++) base.rotated(r)]) {
    final seen = <String>{};
    unique = List.unmodifiable([
      for (var r = 0; r < 4; r++)
        if (seen.add(all[r].key)) r,
    ]);
  }

  final List<Shape> all;
  late final List<int> unique;

  Shape operator [](int r) => all[r % 4];
}
