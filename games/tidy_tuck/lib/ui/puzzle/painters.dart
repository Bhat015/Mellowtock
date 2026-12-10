import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../game/game.dart';
import '../palette.dart';
import 'geometry.dart';

/// Draws the open box: wooden (or tin, or plastic) frame, felt, stitches,
/// built-in dividers and coloured compartments.
class TuckBoxPainter extends CustomPainter {
  TuckBoxPainter(this.geometry, this.style);

  final BoxGeometry geometry;
  final RoomStyle style;

  Level get level => geometry.level;

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    final c = g.cell;
    final t = g.frame;
    // Paint relative to the play area: this painter fills the whole stack.
    final inBox = <Rect>[];
    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        if (level.inBox(x, y)) inBox.add(g.cellRect(x, y));
      }
    }
    Path union(double inflate, double radius) {
      final p = Path()..fillType = PathFillType.nonZero;
      for (final r in inBox) {
        p.addRRect(RRect.fromRectAndRadius(r.inflate(inflate), Radius.circular(radius)));
      }
      return p;
    }

    // Soft shadow under the box.
    canvas.drawPath(
      union(t, t * 1.1).shift(Offset(0, c * .16)),
      Paint()
        ..color = Colors.black.withValues(alpha: .16)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, c * .18),
    );
    // Frame: dark rim, then the frame face with a gentle top light.
    canvas.drawPath(union(t + c * .045, t * 1.15), Paint()..color = style.frameDeep);
    final bounds = g.outer;
    canvas.drawPath(
      union(t, t * 1.1),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(style.frame, Colors.white, .18)!, style.frame, Color.lerp(style.frame, Colors.black, .1)!],
          stops: const [0, .45, 1],
        ).createShader(bounds),
    );
    // A thin highlight along the top of the frame.
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(bounds.left, bounds.top, bounds.right, bounds.top + t * .7));
    canvas.drawPath(
      union(t - c * .04, t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = c * .035
        ..color = Colors.white.withValues(alpha: .35),
    );
    canvas.restore();
    // Well rim inside the frame.
    canvas.drawPath(union(c * .05, c * .12), Paint()..color = Color.lerp(style.frame, Colors.black, .28)!);
    // Felt.
    final felt = Path();
    for (final r in inBox) {
      felt.addRect(r);
    }
    canvas.drawPath(
      felt,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(style.felt, Colors.white, .12)!, style.felt],
        ).createShader(g.grid),
    );
    // Compartments.
    if (level.hasZones) {
      for (var y = 0; y < level.height; y++) {
        for (var x = 0; x < level.width; x++) {
          final z = level.zoneAt(x, y);
          final zs = zoneStyles[z];
          if (zs == null || !level.isOpen(x, y)) continue;
          paintZoneCell(canvas, g.cellRect(x, y), zs, c);
        }
      }
    }
    // Felt texture: a few deterministic flecks per square.
    final fleck = Paint()..color = style.feltDeep.withValues(alpha: .22);
    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        if (!level.isOpen(x, y)) continue;
        final r = g.cellRect(x, y);
        var s = (x * 73856093) ^ (y * 19349663) ^ level.id.hashCode;
        for (var k = 0; k < 5; k++) {
          s = (s * 1103515245 + 12345) & 0x7fffffff;
          final fx = (s % 1000) / 1000;
          s = (s * 1103515245 + 12345) & 0x7fffffff;
          final fy = (s % 1000) / 1000;
          canvas.drawCircle(Offset(r.left + (.12 + fx * .76) * c, r.top + (.12 + fy * .76) * c), c * .018, fleck);
        }
      }
    }
    // Inner shadow along edges that meet the frame.
    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        if (!level.inBox(x, y)) continue;
        final r = g.cellRect(x, y);
        void strip(Rect s, Alignment from, Alignment to, double a) {
          canvas.drawRect(
            s,
            Paint()
              ..shader = LinearGradient(
                begin: from,
                end: to,
                colors: [Colors.black.withValues(alpha: a), Colors.black.withValues(alpha: 0)],
              ).createShader(s),
          );
        }

        final w = c * .16;
        if (!level.inBox(x, y - 1)) strip(Rect.fromLTWH(r.left, r.top, c, w), Alignment.topCenter, Alignment.bottomCenter, .18);
        if (!level.inBox(x - 1, y)) strip(Rect.fromLTWH(r.left, r.top, w, c), Alignment.centerLeft, Alignment.centerRight, .12);
        if (!level.inBox(x + 1, y)) strip(Rect.fromLTWH(r.right - w * .7, r.top, w * .7, c), Alignment.centerRight, Alignment.centerLeft, .08);
        if (!level.inBox(x, y + 1)) strip(Rect.fromLTWH(r.left, r.bottom - w * .6, c, w * .6), Alignment.bottomCenter, Alignment.topCenter, .06);
      }
    }
    // Stitched seams between squares.
    final seam = Paint()
      ..color = style.feltDeep.withValues(alpha: .55)
      ..strokeWidth = math.max(1.0, c * .03)
      ..strokeCap = StrokeCap.round;
    void stitches(Offset a, Offset b) {
      const n = 4;
      for (var i = 0; i < n; i++) {
        final t0 = (i + .25) / n, t1 = (i + .75) / n;
        canvas.drawLine(Offset.lerp(a, b, t0)!, Offset.lerp(a, b, t1)!, seam);
      }
    }

    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        if (!level.isOpen(x, y)) continue;
        final r = g.cellRect(x, y);
        if (level.isOpen(x + 1, y)) stitches(r.topRight + Offset(0, c * .1), r.bottomRight - Offset(0, c * .1));
        if (level.isOpen(x, y + 1)) stitches(r.bottomLeft + Offset(c * .1, 0), r.bottomRight - Offset(c * .1, 0));
      }
    }
    // Built-in dividers: raised blocks in the frame colour.
    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        if (!level.isDivider(x, y)) continue;
        final r = g.cellRect(x, y).deflate(c * .04);
        final rr = RRect.fromRectAndRadius(r, Radius.circular(c * .2));
        canvas.drawRRect(rr.shift(Offset(0, c * .05)), Paint()..color = style.frameDeep);
        canvas.drawRRect(
          rr,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(style.frame, Colors.white, .22)!, style.frame],
            ).createShader(r),
        );
        // A little screw head so it reads as part of the box.
        final cc = r.center;
        canvas.drawCircle(cc, c * .09, Paint()..color = style.frameDeep.withValues(alpha: .7));
        canvas.drawLine(cc - Offset(c * .055, 0), cc + Offset(c * .055, 0),
            Paint()..color = Color.lerp(style.frame, Colors.white, .3)!..strokeWidth = c * .025);
      }
    }
  }

  @override
  bool shouldRepaint(TuckBoxPainter old) =>
      old.geometry.cell != geometry.cell || old.geometry.origin != geometry.origin || old.geometry.level != level || old.style != style;
}

/// Compartment felt: tinted with a pattern so colour is never the only cue.
void paintZoneCell(Canvas canvas, Rect r, ZoneStyle zs, double c) {
  canvas.save();
  canvas.clipRect(r);
  canvas.drawRect(r, Paint()..color = zs.color);
  final ink = Paint()
    ..color = Color.lerp(zs.color, Colors.black, .22)!.withValues(alpha: .55)
    ..strokeWidth = c * .06
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  switch (zs.pattern) {
    case ZonePattern.dots:
      final dot = Paint()..color = ink.color;
      for (var i = 0; i < 3; i++) {
        for (var j = 0; j < 3; j++) {
          final o = (j.isOdd ? .5 : 0) / 3;
          canvas.drawCircle(Offset(r.left + ((i + .5) / 3 + o) * c, r.top + (j + .5) / 3 * c), c * .055, dot);
        }
      }
    case ZonePattern.stripes:
      for (var k = -3; k <= 3; k++) {
        final x = r.left + k * c * .32;
        canvas.drawLine(Offset(x, r.bottom), Offset(x + c, r.top), ink);
      }
    case ZonePattern.checks:
      final sq = Paint()..color = ink.color.withValues(alpha: .35);
      const n = 4;
      for (var i = 0; i < n; i++) {
        for (var j = 0; j < n; j++) {
          if ((i + j).isEven) canvas.drawRect(Rect.fromLTWH(r.left + i * c / n, r.top + j * c / n, c / n, c / n), sq);
        }
      }
    case ZonePattern.waves:
      for (var j = 0; j < 3; j++) {
        final y = r.top + (j + .5) / 3 * c;
        final p = Path()..moveTo(r.left, y);
        for (var i = 0; i < 4; i++) {
          final x0 = r.left + i * c / 4;
          p.quadraticBezierTo(x0 + c / 8, y + (i.isEven ? -1 : 1) * c * .08, x0 + c / 4, y);
        }
        canvas.drawPath(p, ink..strokeWidth = c * .045);
      }
  }
  canvas.restore();
}

/// The felt mat the tray items wait on.
class TrayMatPainter extends CustomPainter {
  TrayMatPainter(this.rect, this.style);
  final Rect rect;
  final RoomStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(26));
    canvas.drawRRect(
      rr.shift(const Offset(0, 3)),
      Paint()
        ..color = Colors.black.withValues(alpha: .07)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRRect(rr, Paint()..color = Color.lerp(style.felt, Colors.white, .55)!);
    final stitch = Paint()
      ..color = style.feltDeep.withValues(alpha: .6)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final inner = rr.deflate(7);
    final path = Path()..addRRect(inner);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 11) {
        final seg = m.extractPath(d, d + 5.5);
        canvas.drawPath(seg, stitch);
      }
    }
  }

  @override
  bool shouldRepaint(TrayMatPainter old) => old.rect != rect || old.style != style;
}

/// Where a dragged item would land (sage) or why it can't (coral).
class GhostPainter extends CustomPainter {
  GhostPainter({required this.geometry, required this.cells, required this.ok, this.pulse = 0, this.hint = false});
  final BoxGeometry geometry;
  final List<Cell> cells;
  final bool ok;
  final double pulse;
  final bool hint;

  @override
  void paint(Canvas canvas, Size size) {
    if (cells.isEmpty) return;
    final c = geometry.cell;
    final color = hint ? TT.star : (ok ? TT.ghostOk : TT.ghostBad);
    final fill = Paint()..color = color.withValues(alpha: hint ? .22 + .14 * pulse : (ok ? .30 : .10));
    final set = cells.toSet();
    final path = Path();
    for (final cell in cells) {
      if (!geometry.level.inBox(cell.x, cell.y)) continue;
      final r = geometry.cellRect(cell.x, cell.y).deflate(c * .05);
      path.addRRect(RRect.fromRectAndRadius(r, Radius.circular(c * .18)));
      if (set.contains(Cell(cell.x + 1, cell.y))) {
        path.addRect(Rect.fromLTRB(r.right - c * .2, r.top, r.right + c * .3, r.bottom));
      }
      if (set.contains(Cell(cell.x, cell.y + 1))) {
        path.addRect(Rect.fromLTRB(r.left, r.bottom - c * .2, r.right, r.bottom + c * .3));
      }
    }
    canvas.drawPath(path, fill);
    final outline = Paint()
      ..color = color.withValues(alpha: hint ? .9 : (ok ? .85 : .75))
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, c * .055);
    // Dashed outline around each square's outer edges.
    for (final cell in cells) {
      if (!geometry.level.inBox(cell.x, cell.y)) continue;
      final r = geometry.cellRect(cell.x, cell.y).deflate(c * .05);
      void dash(Offset a, Offset b) {
        const n = 3;
        for (var i = 0; i < n; i++) {
          canvas.drawLine(Offset.lerp(a, b, (i + .15) / n)!, Offset.lerp(a, b, (i + .85) / n)!, outline);
        }
      }

      if (!set.contains(Cell(cell.x, cell.y - 1))) dash(r.topLeft, r.topRight);
      if (!set.contains(Cell(cell.x, cell.y + 1))) dash(r.bottomLeft, r.bottomRight);
      if (!set.contains(Cell(cell.x - 1, cell.y))) dash(r.topLeft, r.bottomLeft);
      if (!set.contains(Cell(cell.x + 1, cell.y))) dash(r.topRight, r.bottomRight);
    }
  }

  @override
  bool shouldRepaint(GhostPainter old) =>
      old.cells != cells || old.ok != ok || old.pulse != pulse || old.geometry.cell != geometry.cell || old.geometry.origin != geometry.origin;
}

/// Threads between friends that must touch, and a heart when they do.
class PairPainter extends CustomPainter {
  PairPainter({required this.geometry, required this.board, required this.alert});
  final BoxGeometry geometry;
  final BoardState board;
  final double alert;

  @override
  void paint(Canvas canvas, Size size) {
    final c = geometry.cell;
    var index = 0;
    for (final (a, b) in board.pairs) {
      final color = pairColors[index++ % pairColors.length];
      final pa = board.placementOf(a), pb = board.placementOf(b);
      if (pa == null || pb == null) continue;
      final ka = board.level.piece(a).kind, kb = board.level.piece(b).kind;
      final ca = pa.cellsFor(ka), cb = pb.cellsFor(kb);
      if (board.touching(a, b)) {
        // Heart on the first shared edge.
        for (final x in ca) {
          for (final y in cb) {
            if ((x.x - y.x).abs() + (x.y - y.y).abs() == 1) {
              final ra = geometry.cellRect(x.x, x.y), rb = geometry.cellRect(y.x, y.y);
              _heart(canvas, Offset.lerp(ra.center, rb.center, .5)!, c * .2, color);
              return;
            }
          }
        }
      } else {
        Offset mid(List<Cell> cells) {
          var sx = 0.0, sy = 0.0;
          for (final k in cells) {
            sx += k.x + .5;
            sy += k.y + .5;
          }
          return geometry.origin + Offset(sx / cells.length, sy / cells.length) * c;
        }

        final p0 = mid(ca), p1 = mid(cb);
        final paint = Paint()
          ..color = color.withValues(alpha: .55 + .45 * alert)
          ..strokeWidth = c * (.05 + .03 * alert)
          ..strokeCap = StrokeCap.round;
        final len = (p1 - p0).distance;
        final n = math.max(2, (len / (c * .22)).floor());
        for (var i = 0; i < n; i += 2) {
          canvas.drawLine(Offset.lerp(p0, p1, i / n)!, Offset.lerp(p0, p1, (i + 1) / n)!, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(PairPainter old) => true;
}

void _heart(Canvas canvas, Offset center, double r, Color color) {
  final p = heartPath(center, r);
  canvas.drawPath(p.shift(Offset(0, r * .15)), Paint()..color = Colors.black.withValues(alpha: .18));
  canvas.drawPath(p, Paint()..color = color);
  canvas.drawPath(
    p,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .22,
  );
}

Path heartPath(Offset c, double r) {
  return Path()
    ..moveTo(c.dx, c.dy + r * .9)
    ..cubicTo(c.dx - r * 1.4, c.dy - r * .1, c.dx - r * .8, c.dy - r * 1.2, c.dx, c.dy - r * .45)
    ..cubicTo(c.dx + r * .8, c.dy - r * 1.2, c.dx + r * 1.4, c.dy - r * .1, c.dx, c.dy + r * .9)
    ..close();
}

/// The lid that closes over a finished box.
class LidPainter extends CustomPainter {
  LidPainter(this.style);
  final RoomStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final radius = Radius.circular(size.shortestSide * .12);
    final rr = RRect.fromRectAndRadius(r, radius);
    canvas.drawRRect(
      rr.shift(Offset(0, size.height * .03)),
      Paint()
        ..color = Colors.black.withValues(alpha: .22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.shortestSide * .04),
    );
    canvas.drawRRect(rr, Paint()..color = style.frameDeep);
    canvas.drawRRect(
      rr.deflate(size.shortestSide * .02),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(style.frame, Colors.white, .25)!, style.frame],
        ).createShader(r),
    );
    // A raised inner panel.
    final inner = rr.deflate(size.shortestSide * .09);
    canvas.drawRRect(inner, Paint()..color = Color.lerp(style.frame, Colors.black, .08)!);
    canvas.drawRRect(
      inner.deflate(size.shortestSide * .012),
      Paint()..color = Color.lerp(style.frame, Colors.white, .1)!,
    );
    // Label card with a heart.
    final lw = size.width * .42, lh = math.min(size.height * .26, lw * .5);
    final label = RRect.fromRectAndRadius(
      Rect.fromCenter(center: r.center, width: lw, height: lh),
      Radius.circular(lh * .2),
    );
    canvas.drawRRect(label.inflate(2), Paint()..color = style.frameDeep);
    canvas.drawRRect(label, Paint()..color = const Color(0xFFFFFBF2));
    final hp = heartPath(r.center, lh * .26);
    canvas.drawPath(hp, Paint()..color = TT.coral);
  }

  @override
  bool shouldRepaint(LidPainter old) => old.style != style;
}
