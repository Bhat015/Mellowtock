import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart' hide Simulation;
import '../game/game.dart';
import 'theme.dart';

Offset at(Vec2 p) => Offset(p.x, p.y);

class ContraptionPainter extends CustomPainter {
  final GameLevel level;
  final List<Placement> placements;
  final Simulation? simulation;
  final String? selectedId;
  final List<Vec2> trail;
  final ValueNotifier<double> clock;
  final bool reducedMotion;
  final bool showSockets;
  final int? hintSocket;
  final Vec2? dragPosition;
  ContraptionPainter({
    required this.level,
    required this.placements,
    required this.clock,
    required this.trail,
    this.simulation,
    this.selectedId,
    this.reducedMotion = false,
    this.showSockets = true,
    this.hintSocket,
    this.dragPosition,
  }) : super(repaint: clock);

  double get time => reducedMotion ? 0 : clock.value;
  void line(Canvas c, Offset a, Offset b, Color color, double width) =>
      c.drawLine(
        a,
        b,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
  void label(
    Canvas c,
    String text,
    Offset p, {
    double size = 10,
    Color color = MayhemColors.muted,
    bool center = true,
    String font = 'DM Sans',
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontFamily: font,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, p - Offset(center ? tp.width / 2 : 0, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / boardWidth, size.height / boardHeight);
    final bounds = const Rect.fromLTWH(0, 0, boardWidth, boardHeight);
    canvas.clipRRect(
      RRect.fromRectAndRadius(bounds, const Radius.circular(24)),
    );
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFAED), Color(0xFFF8E9D2)],
        ).createShader(bounds),
    );
    _room(canvas);
    if (showSockets) {
      for (var i = 0; i < level.sockets.length; i++) {
        final p = at(level.sockets[i]);
        final highlighted = hintSocket == i;
        canvas.drawCircle(
          p,
          highlighted ? 25 : 20,
          Paint()
            ..color = (highlighted ? MayhemColors.coral : MayhemColors.teal)
                .withValues(alpha: .06),
        );
        final pen = Paint()
          ..color = (highlighted ? MayhemColors.coral : MayhemColors.teal)
              .withValues(alpha: .4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3;
        for (var a = 0; a < 12; a++) {
          canvas.drawArc(
            Rect.fromCircle(center: p, radius: highlighted ? 25 : 20),
            a * math.pi / 6,
            .24,
            false,
            pen,
          );
        }
        label(canvas, '${i + 1}', p + const Offset(0, 30), size: 10);
      }
    }
    final parts = simulation?.parts ?? level.resolveParts(placements);
    for (final part in parts) {
      _part(
        canvas,
        part.id == selectedId && dragPosition != null
            ? Part(
                id: part.id,
                kind: part.kind,
                position: dragPosition!,
                rotation: part.rotation,
                length: part.length,
                strength: part.strength,
                movable: true,
              )
            : part,
      );
    }
    _spout(canvas);
    _bowl(canvas);
    if (trail.length > 1) {
      for (var i = 1; i < trail.length; i++) {
        final opacity = .05 + .3 * i / trail.length;
        line(
          canvas,
          at(trail[i - 1]),
          at(trail[i]),
          MayhemColors.gold.withValues(alpha: opacity),
          2.5,
        );
      }
    }
    if (simulation case final sim?) {
      for (final impact in sim.impacts) {
        final age = sim.elapsed - impact.time;
        if (age > 0.45) continue;
        final t = age / .45;
        for (var i = 0; i < 5; i++) {
          final a = i * 1.256 + impact.position.x;
          final p =
              at(impact.position) +
              Offset(math.cos(a), math.sin(a)) * (8 + t * 22);
          canvas.drawCircle(
            p,
            (1 - t) * 2,
            Paint()..color = MayhemColors.gold.withValues(alpha: 1 - t),
          );
        }
      }
    }
    final ball = simulation?.ballPosition ?? level.source;
    final spin = (simulation?.elapsed ?? 0) * 4;
    drawBiscuit(canvas, at(ball), biscuitRadius, spin);
    if (simulation?.status == SimulationStatus.won) {
      final p = at(level.goal.center);
      for (var i = 0; i < 24; i++) {
        final phase = (time * .65 + i * .049) % 1;
        final a = i * 2.399;
        final r = 24 + phase * 85;
        final q = p + Offset(math.cos(a) * r, math.sin(a) * r - phase * 45);
        canvas.save();
        canvas.translate(q.dx, q.dy);
        canvas.rotate(a + time);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-2, -4, 4, 8),
            const Radius.circular(1),
          ),
          Paint()
            ..color = [
              MayhemColors.coral,
              MayhemColors.teal,
              MayhemColors.gold,
            ][i % 3].withValues(alpha: 1 - phase),
        );
        canvas.restore();
      }
    }
    canvas.restore();
  }

  void _room(Canvas c) {
    // Low-contrast scenery stays behind the mechanical silhouettes.
    for (var x = 18.0; x < 400; x += 26) {
      for (var y = 22.0; y < 500; y += 26) {
        c.drawCircle(
          Offset(x, y),
          .65,
          Paint()..color = MayhemColors.teal.withValues(alpha: .11),
        );
      }
    }
    final sunlight = Path()
      ..moveTo(250, 0)
      ..lineTo(340, 0)
      ..lineTo(125, 520)
      ..lineTo(20, 520)
      ..close();
    c.drawPath(sunlight, Paint()..color = Colors.white.withValues(alpha: .18));
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 503, 400, 20),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFE5C5A0),
    );
    line(
      c,
      const Offset(0, 503),
      const Offset(400, 503),
      const Color(0xFFF2D8B6),
      3,
    );
    for (var i = 0; i < 5; i++) {
      line(
        c,
        Offset(22 + i * 81.0, 512),
        Offset(58 + i * 81.0, 512),
        const Color(0xFFD6B28E),
        .6,
      );
    }
    // Hanging pennants and the little workshop tag.
    line(
      c,
      const Offset(300, 18),
      const Offset(389, 27),
      MayhemColors.muted.withValues(alpha: .25),
      1,
    );
    for (var i = 0; i < 4; i++) {
      final x = 312 + i * 19.0;
      c.drawPath(
        Path()
          ..moveTo(x, 19 + i * 2.0)
          ..lineTo(x + 12, 20 + i * 2.0)
          ..lineTo(x + 6, 35 + i * 2.0)
          ..close(),
        Paint()
          ..color = [
            MayhemColors.mint,
            MayhemColors.coral,
            MayhemColors.gold,
          ][i % 3].withValues(alpha: .5),
      );
    }
    label(
      c,
      'THE LITTLE WORKSHOP',
      const Offset(18, 21),
      center: false,
      size: 8,
      color: MayhemColors.teal.withValues(alpha: .6),
    );
    drawCreature(
      c,
      const Offset(365, 478),
      .48,
      time,
      simulation?.status == SimulationStatus.won,
    );
  }

  void _spout(Canvas c) {
    final p = at(level.source);
    final tube = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        p.dx - 13,
        math.max(35, p.dy - 45),
        26,
        math.min(36, p.dy - 35),
      ),
      const Radius.circular(8),
    );
    c.drawRRect(tube, Paint()..color = MayhemColors.ink.withValues(alpha: .1));
    c.drawRRect(
      tube.shift(const Offset(0, -3)),
      Paint()..color = MayhemColors.teal,
    );
    c.drawOval(
      Rect.fromCenter(center: p - const Offset(0, 10), width: 26, height: 9),
      Paint()..color = MayhemColors.ink,
    );
    c.drawOval(
      Rect.fromCenter(center: p - const Offset(0, 12), width: 20, height: 5),
      Paint()..color = MayhemColors.mint,
    );
    if (simulation == null) {
      label(c, 'START', p + const Offset(0, -52), size: 8);
    }
  }

  void _bowl(Canvas c) {
    final g = level.goal;
    final center = g.center.x;
    final top = g.top + g.height * .1;
    final width = g.width + 12;
    final bowl = Path()
      ..moveTo(center - width / 2, top)
      ..quadraticBezierTo(
        center - width / 2 + 3,
        g.bottom + 12,
        center,
        g.bottom + 12,
      )
      ..quadraticBezierTo(
        center + width / 2 - 3,
        g.bottom + 12,
        center + width / 2,
        top,
      )
      ..close();
    c.drawOval(
      Rect.fromCenter(
        center: Offset(center, g.bottom + 16),
        width: width * .8,
        height: 8,
      ),
      Paint()..color = MayhemColors.ink.withValues(alpha: .08),
    );
    c.drawPath(
      bowl,
      Paint()
        ..shader =
            const LinearGradient(
              colors: [Color(0xFFFAE3B8), Color(0xFFF9F0D9), Color(0xFFE2C594)],
            ).createShader(
              Rect.fromLTWH(center - width / 2, top, width, g.height + 12),
            ),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(center, top), width: width, height: 11),
      Paint()..color = const Color(0xFFD3AF79),
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(center, top - 2),
        width: width - 5,
        height: 7,
      ),
      Paint()..color = const Color(0xFFFFF4DC),
    );
    for (var i = -1; i <= 1; i++) {
      c.save();
      c.translate(center + i * 14, top + 16);
      c.rotate(i * .4);
      c.drawOval(
        const Rect.fromLTWH(-2, -4, 4, 9),
        Paint()..color = MayhemColors.teal.withValues(alpha: .7),
      );
      c.restore();
    }
    label(
      c,
      'DELIVERY',
      Offset(center, g.bottom + 29),
      size: 8,
      color: MayhemColors.teal,
    );
  }

  void _part(Canvas c, Part part) {
    final selected = part.id == selectedId && showSockets;
    c.save();
    c.translate(part.position.x, part.position.y);
    c.rotate(part.rotation);
    if (selected) {
      final r = part.kind == PartKind.fan
          ? const Rect.fromLTWH(-23, -23, 46, 46)
          : Rect.fromLTWH(-part.length / 2 - 7, -13, part.length + 14, 26);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(14)),
        Paint()..color = MayhemColors.coral.withValues(alpha: .12),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(14)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = MayhemColors.coral,
      );
    }
    if (part.kind == PartKind.fan) {
      for (var i = 0; i < 5; i++) {
        final progress = (time * (simulation == null ? .22 : .8) + i / 5) % 1;
        final x = 25 + progress * 125;
        final y = (i - 2) * 15.0;
        final path = Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 10, y - 4, x + 22, y);
        c.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = MayhemColors.teal.withValues(alpha: (1 - progress) * .25),
        );
      }
      c.drawCircle(
        const Offset(1, 3),
        19,
        Paint()..color = MayhemColors.ink.withValues(alpha: .12),
      );
      c.drawCircle(Offset.zero, 18, Paint()..color = MayhemColors.teal);
      c.drawCircle(Offset.zero, 15, Paint()..color = MayhemColors.mint);
      c.save();
      c.rotate(time * (simulation == null ? 1.7 : 9));
      for (var i = 0; i < 4; i++) {
        c.rotate(math.pi / 2);
        c.drawOval(
          const Rect.fromLTWH(0, -4, 13, 8),
          Paint()..color = MayhemColors.cream,
        );
      }
      c.restore();
      c.drawCircle(Offset.zero, 4, Paint()..color = MayhemColors.gold);
      final arrow = Path()
        ..moveTo(26, -4)
        ..lineTo(33, 0)
        ..lineTo(26, 4);
      c.drawPath(
        arrow,
        Paint()
          ..color = MayhemColors.teal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    } else {
      if (part.kind == PartKind.spring) {
        final coil = Path()..moveTo(-part.length * .35, 6);
        for (var i = 0; i < 9; i++) {
          coil.lineTo(
            -part.length * .35 + i * part.length * .7 / 8,
            i.isEven ? 20 : 9,
          );
        }
        c.drawPath(
          coil,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..color = MayhemColors.teal,
        );
        line(
          c,
          Offset(-part.length * .4, 22),
          Offset(part.length * .4, 22),
          MayhemColors.teal,
          5,
        );
      }
      final plank = RRect.fromRectAndRadius(
        Rect.fromLTWH(-part.length / 2, -3, part.length, 6),
        const Radius.circular(3),
      );
      c.drawRRect(
        plank.shift(const Offset(1, 5)),
        Paint()..color = MayhemColors.ink.withValues(alpha: .13),
      );
      c.drawRRect(
        plank,
        Paint()
          ..color = part.kind == PartKind.spring
              ? MayhemColors.teal
              : (part.movable ? MayhemColors.coral : const Color(0xFFCBA574)),
      );
      line(
        c,
        Offset(-part.length / 2 + 5, -2),
        Offset(part.length / 2 - 5, -2),
        Colors.white.withValues(alpha: .45),
        1,
      );
      for (final x in [-part.length / 2 + 8, part.length / 2 - 8]) {
        c.drawCircle(
          Offset(x, 0),
          1.6,
          Paint()..color = MayhemColors.cream.withValues(alpha: .7),
        );
      }
    }
    c.restore();
    if (part.movable && showSockets) {
      final idx = level.gadgets.indexWhere((g) => g.id == part.id);
      c.drawCircle(
        at(part.position) + const Offset(0, -28),
        9,
        Paint()..color = selected ? MayhemColors.coral : MayhemColors.ink,
      );
      label(
        c,
        '${idx + 1}',
        at(part.position) + const Offset(0, -28),
        size: 10,
        color: Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ContraptionPainter oldDelegate) => true;
}

void drawBiscuit(Canvas c, Offset p, double radius, double rotation) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rotation);
  final path = Path();
  for (var i = 0; i < 40; i++) {
    final a = i * math.pi / 20;
    final r = radius * (i % 4 == 0 ? 1 : .94);
    if (i == 0) {
      path.moveTo(math.cos(a) * r, math.sin(a) * r);
    } else {
      path.lineTo(math.cos(a) * r, math.sin(a) * r);
    }
  }
  path.close();
  c.drawPath(
    path.shift(const Offset(1, 2)),
    Paint()..color = const Color(0xFFAC713A),
  );
  c.drawPath(
    path,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(-3, -3), 14, const [
        Color(0xFFFFD88B),
        Color(0xFFD99742),
      ]),
  );
  c.drawCircle(
    Offset.zero,
    radius * .66,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = const Color(0xFFC08B43),
  );
  for (final q in [
    const Offset(-3, -3),
    const Offset(3, -2),
    const Offset(0, 3),
  ]) {
    c.drawCircle(q, 1.2, Paint()..color = const Color(0xFFAD793D));
  }
  c.restore();
}

void drawCreature(Canvas c, Offset p, double scale, double time, bool happy) {
  c.save();
  c.translate(
    p.dx,
    p.dy + (happy ? math.sin(time * 7) * 4 : math.sin(time * 2) * 1.5),
  );
  c.scale(scale);
  c.drawOval(
    const Rect.fromLTWH(-29, 25, 58, 10),
    Paint()..color = MayhemColors.ink.withValues(alpha: .1),
  );
  final body = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(-25, -30),
      const Offset(25, 28),
      const [Color(0xFFC1E1CF), Color(0xFF82BBA7)],
    );
  c.drawOval(const Rect.fromLTWH(-26, -41, 16, 38), body);
  c.drawOval(const Rect.fromLTWH(9, -37, 15, 33), body);
  c.drawOval(const Rect.fromLTWH(-32, -23, 64, 58), body);
  c.drawOval(
    const Rect.fromLTWH(-15, 3, 30, 25),
    Paint()..color = const Color(0xFFF6E5C2),
  );
  c.drawOval(const Rect.fromLTWH(-25, 27, 19, 9), body);
  c.drawOval(const Rect.fromLTWH(6, 27, 19, 9), body);
  for (final x in [-11.0, 11.0]) {
    if (happy) {
      c.drawArc(
        Rect.fromCenter(center: Offset(x, -6), width: 8, height: 7),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = MayhemColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    } else {
      final blink = time % 4 > .0 && time % 4 < .12;
      c.drawOval(
        Rect.fromCenter(center: Offset(x, -6), width: 5, height: blink ? 1 : 8),
        Paint()..color = MayhemColors.ink,
      );
      if (!blink) {
        c.drawCircle(Offset(x - 1, -8), .9, Paint()..color = Colors.white);
      }
    }
    c.drawOval(
      Rect.fromCenter(center: Offset(x * 1.6, 1), width: 8, height: 4),
      Paint()..color = MayhemColors.coral.withValues(alpha: .6),
    );
  }
  c.drawArc(
    const Rect.fromLTWH(-4, -2, 8, 6),
    0,
    math.pi,
    false,
    Paint()
      ..color = MayhemColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round,
  );
  c.restore();
}
