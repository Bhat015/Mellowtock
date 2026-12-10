import 'dart:math' as math;
import 'dart:ui';

import '../../game/game.dart';

/// Where the box sits on screen and how big a square is.
class BoxGeometry {
  BoxGeometry(this.level, this.cell, this.origin);

  final Level level;
  final double cell;

  /// Top-left of square (0, 0) in play-area coordinates.
  final Offset origin;

  double get frame => cell * 0.30;

  Rect get grid => Rect.fromLTWH(origin.dx, origin.dy, level.width * cell, level.height * cell);
  Rect get outer => grid.inflate(frame);

  Rect cellRect(int x, int y) => Rect.fromLTWH(origin.dx + x * cell, origin.dy + y * cell, cell, cell);

  Offset toGrid(Offset p) => (p - origin) / cell;

  Rect placementRect(String kind, int x, int y, int rot) {
    final s = orientationsOf(kind)[rot];
    return Rect.fromLTWH(origin.dx + x * cell, origin.dy + y * cell, s.width * cell, s.height * cell);
  }

  /// Highest in-box square on the right, where Tuck sits.
  Offset tuckAnchor() {
    for (var y = 0; y < level.height; y++) {
      for (var x = level.width - 1; x >= 0; x--) {
        if (level.inBox(x, y)) return Offset(origin.dx + (x + .5) * cell, origin.dy + y * cell - frame);
      }
    }
    return outer.topRight;
  }
}

/// One item waiting in the tray, at its current rotation.
class TrayItem {
  const TrayItem(this.id, this.width, this.height);
  final String id;
  final int width;
  final int height;
}

class TrayLayout {
  const TrayLayout(this.cell, this.rects, this.height);
  final double cell;
  final Map<String, Rect> rects;
  final double height;
}

/// Lays tray items out in centred rows, in a stable order.
TrayLayout flowTray(List<TrayItem> items, double cell, Rect area) {
  final gap = math.max(10.0, cell * .5);
  final rows = <List<TrayItem>>[];
  var row = <TrayItem>[];
  var rowWidth = 0.0;
  for (final item in items) {
    final w = item.width * cell;
    final next = row.isEmpty ? w : rowWidth + gap + w;
    if (row.isNotEmpty && next > area.width) {
      rows.add(row);
      row = [item];
      rowWidth = w;
    } else {
      row.add(item);
      rowWidth = next;
    }
  }
  if (row.isNotEmpty) rows.add(row);
  var total = 0.0;
  final heights = <double>[];
  for (final r in rows) {
    final h = r.map((i) => i.height).fold<int>(0, math.max) * cell;
    heights.add(h);
    total += h;
  }
  total += gap * math.max(0, rows.length - 1);
  final rects = <String, Rect>{};
  var y = area.top + math.max(0, (area.height - total) / 2);
  for (var i = 0; i < rows.length; i++) {
    final r = rows[i];
    final w = r.fold<double>(0, (s, it) => s + it.width * cell) + gap * (r.length - 1);
    var x = area.left + (area.width - w) / 2;
    for (final it in r) {
      final iw = it.width * cell, ih = it.height * cell;
      rects[it.id] = Rect.fromLTWH(x, y + (heights[i] - ih) / 2, iw, ih);
      x += iw + gap;
    }
    y += heights[i] + gap;
  }
  return TrayLayout(cell, rects, total);
}

/// The largest tray square (up to [maxCell]) at which every item fits.
double fitTrayCell(List<TrayItem> items, Rect area, double maxCell, {double minCell = 12}) {
  if (items.isEmpty) return maxCell;
  bool fits(double c) {
    if (items.any((i) => i.width * c > area.width)) return false;
    return flowTray(items, c, area).height <= area.height;
  }

  if (fits(maxCell)) return maxCell;
  var lo = minCell, hi = maxCell;
  for (var i = 0; i < 18; i++) {
    final mid = (lo + hi) / 2;
    if (fits(mid)) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo;
}

/// Best place to drop an item whose top-left is at grid position [g].
/// Tries nearby anchors so slightly sloppy drops still land where meant.
(int, int)? snapAnchor(BoardState board, String id, Offset g, {double reach = .72}) {
  final bx = g.dx.round(), by = g.dy.round();
  (int, int)? best;
  var bestD = double.infinity;
  for (var dy = -1; dy <= 1; dy++) {
    for (var dx = -1; dx <= 1; dx++) {
      final ax = bx + dx, ay = by + dy;
      final d = math.sqrt(math.pow(ax - g.dx, 2) + math.pow(ay - g.dy, 2));
      if (d > reach || d >= bestD) continue;
      if (board.fits(id, ax, ay)) {
        best = (ax, ay);
        bestD = d;
      }
    }
  }
  return best;
}
