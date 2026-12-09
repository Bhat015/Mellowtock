import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart' hide Simulation;
import '../game/game.dart';
import 'theme.dart';
import 'world_style.dart';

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
  final Color? biscuitColor;
  final Color trailColor;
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
    this.biscuitColor,
    this.trailColor = MayhemColors.gold,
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
    WorldScenery(
      level.worldIndex,
      time: time,
    ).paint(canvas, const Size(boardWidth, boardHeight));
    _room(canvas);
    _circuits(canvas, linksOnly: true);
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
                switchId: part.switchId,
              )
            : part,
      );
    }
    _spout(canvas);
    _bowl(canvas);
    _circuits(canvas, markersOnly: true);
    if (trail.length > 1) {
      for (var i = 1; i < trail.length; i++) {
        final opacity = .05 + .3 * i / trail.length;
        line(
          canvas,
          at(trail[i - 1]),
          at(trail[i]),
          trailColor.withValues(alpha: opacity),
          2.5,
        );
      }
    }
    if (simulation case final sim? when !reducedMotion) {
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
    drawBiscuit(canvas, at(ball), biscuitRadius, spin, tint: biscuitColor);
    if (!reducedMotion && simulation?.status == SimulationStatus.won) {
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
    label(
      c,
      WorldStyle.forIndex(level.worldIndex).name.toUpperCase(),
      const Offset(18, 21),
      center: false,
      size: 8,
      color: WorldStyle.forIndex(
        level.worldIndex,
      ).accent.withValues(alpha: .65),
    );
    drawCreature(
      c,
      const Offset(365, 478),
      .48,
      time,
      simulation?.status == SimulationStatus.won,
    );
  }

  void _circuits(Canvas c, {bool linksOnly = false, bool markersOnly = false}) {
    final parts = simulation?.parts ?? level.resolveParts(placements);
    for (final sensor in level.switches) {
      final progress = simulation?.switchProgress(sensor.id) ?? 0;
      final triggered =
          simulation?.triggeredSwitches.contains(sensor.id) ?? false;
      final p = at(sensor.position);
      if (!markersOnly) {
        for (final part in parts.where((part) => part.switchId == sensor.id)) {
          final end = at(part.position);
          final path = Path()
            ..moveTo(p.dx, p.dy)
            ..cubicTo(p.dx, end.dy, end.dx, p.dy, end.dx, end.dy);
          c.drawPath(
            path,
            Paint()
              ..color = (triggered ? MayhemColors.teal : MayhemColors.muted)
                  .withValues(alpha: .18)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
        }
      }
      if (linksOnly) continue;
      c.drawCircle(
        p,
        sensor.radius,
        Paint()
          ..color = (triggered ? MayhemColors.mint : MayhemColors.gold)
              .withValues(alpha: .3),
      );
      c.drawCircle(
        p,
        sensor.radius,
        Paint()
          ..color = triggered ? MayhemColors.teal : MayhemColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      c.drawArc(
        Rect.fromCircle(center: p, radius: sensor.radius + 4),
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..color = MayhemColors.teal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      label(c, sensor.id.toUpperCase(), p, size: 9, color: MayhemColors.ink);
      if (sensor.delay > 0) {
        label(
          c,
          '${sensor.delay.toStringAsFixed(1)}s',
          p + Offset(0, sensor.radius + 13),
          size: 8,
        );
      }
    }
    if (linksOnly) return;
    for (final checkpoint in level.checkpoints) {
      final collected =
          simulation?.collectedCheckpoints.contains(checkpoint.id) ?? false;
      final p = at(checkpoint.position);
      c.drawCircle(
        p,
        checkpoint.radius,
        Paint()
          ..color = (collected ? MayhemColors.teal : MayhemColors.gold)
              .withValues(alpha: .12),
      );
      c.drawCircle(
        p,
        checkpoint.radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = collected ? 3 : 1.8
          ..color = collected ? MayhemColors.teal : MayhemColors.gold,
      );
      label(
        c,
        collected ? '✓' : '✦',
        p,
        size: 15,
        color: collected ? MayhemColors.teal : MayhemColors.gold,
      );
      if (showSockets) {
        label(
          c,
          level.requiredCheckpointIds.contains(checkpoint.id)
              ? 'DELIVERY'
              : 'BONUS',
          p + Offset(0, checkpoint.radius + 10),
          size: 8,
        );
      }
    }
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
    if (simulation == null && p.dy >= 85) {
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
    final active =
        simulation?.isPartActive(part) ??
        (part.kind == PartKind.gate || part.switchId == null);
    if (part.kind == PartKind.gate) {
      final half = part.length / 2;
      if (active) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-half, -4, part.length, 8),
            const Radius.circular(3),
          ),
          Paint()..color = MayhemColors.ink,
        );
        for (var x = -half + 6; x < half; x += 14) {
          line(c, Offset(x, -3), Offset(x + 5, 3), MayhemColors.gold, 3);
        }
      } else {
        line(
          c,
          Offset(-half, 0),
          Offset(half, 0),
          MayhemColors.teal.withValues(alpha: .13),
          2,
        );
      }
      for (final x in [-half, half]) {
        c.drawCircle(
          Offset(x, 0),
          7,
          Paint()..color = active ? MayhemColors.coral : MayhemColors.teal,
        );
      }
      if (part.switchId != null) {
        label(c, part.switchId!.toUpperCase(), const Offset(0, -17), size: 9);
      }
      c.restore();
      return;
    }
    if (part.kind == PartKind.bumper) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-part.length / 2, -7, part.length, 14),
          const Radius.circular(7),
        ),
        Paint()..color = MayhemColors.gold.withValues(alpha: .45),
      );
      for (var x = -part.length / 2 + 5; x < part.length / 2; x += 10) {
        line(
          c,
          Offset(x, 4),
          Offset(x + 4, -4),
          MayhemColors.coral.withValues(alpha: .6),
          2,
        );
      }
    }
    if (part.kind == PartKind.belt) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-part.length / 2, -6, part.length, 12),
          const Radius.circular(6),
        ),
        Paint()..color = MayhemColors.ink.withValues(alpha: .3),
      );
      final phase = active
          ? ((time * 20) % 15) * (part.strength < 0 ? -1 : 1)
          : 0.0;
      for (
        var x = -part.length / 2 + 10 + phase;
        x < part.length / 2 - 4;
        x += 15
      ) {
        final dir = part.strength < 0 ? -1.0 : 1.0;
        line(c, Offset(x - 3 * dir, -3), Offset(x, 0), MayhemColors.teal, 1.8);
        line(c, Offset(x, 0), Offset(x - 3 * dir, 3), MayhemColors.teal, 1.8);
      }
    }
    if (part.kind == PartKind.fan) {
      if (active) {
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
              ..color = MayhemColors.teal.withValues(
                alpha: (1 - progress) * .25,
              ),
          );
        }
      }
      c.drawCircle(
        const Offset(1, 3),
        19,
        Paint()..color = MayhemColors.ink.withValues(alpha: .12),
      );
      c.drawCircle(Offset.zero, 18, Paint()..color = MayhemColors.teal);
      c.drawCircle(Offset.zero, 15, Paint()..color = MayhemColors.mint);
      c.save();
      c.rotate(active ? time * (simulation == null ? 1.7 : 9) : 0);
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
          ..color = switch (part.kind) {
            PartKind.spring => MayhemColors.teal,
            PartKind.bumper => MayhemColors.gold,
            PartKind.belt => MayhemColors.teal.withValues(alpha: .3),
            _ => part.movable ? MayhemColors.coral : const Color(0xFFCBA574),
          },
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
    if (part.switchId != null && part.kind != PartKind.gate) {
      label(
        c,
        part.switchId!.toUpperCase(),
        Offset(0, part.kind == PartKind.fan ? 30 : 18),
        size: 9,
        color: active ? MayhemColors.teal : MayhemColors.muted,
      );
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

void drawBiscuit(
  Canvas c,
  Offset p,
  double radius,
  double rotation, {
  Color? tint,
}) {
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
      ..shader = ui.Gradient.radial(const Offset(-3, -3), radius * 1.5, [
        tint == null
            ? const Color(0xFFFFD88B)
            : Color.lerp(tint, Colors.white, .4)!,
        tint ?? const Color(0xFFD99742),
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
