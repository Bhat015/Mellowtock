import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

class WorldStyle {
  final String name, subtitle;
  final Color paper, wash, accent;
  final IconData icon;
  const WorldStyle(
    this.name,
    this.subtitle,
    this.paper,
    this.wash,
    this.accent,
    this.icon,
  );
  static const all = [
    WorldStyle(
      'Biscuit Workshop',
      'A little idea starts here',
      Color(0xFFFFFAED),
      Color(0xFFF8E9D2),
      Color(0xFFAD7046),
      Icons.handyman_outlined,
    ),
    WorldStyle(
      'Glasshouse Gardens',
      'Follow a softer kind of breeze',
      Color(0xFFF3FAE9),
      Color(0xFFDDECDD),
      Color(0xFF527F59),
      Icons.eco_outlined,
    ),
    WorldStyle(
      'Toybox Factory',
      'Tiny switches. Big connections.',
      Color(0xFFFFF1E6),
      Color(0xFFF0DDCD),
      Color(0xFFB36953),
      Icons.precision_manufacturing_outlined,
    ),
    WorldStyle(
      'Clockwork Loft',
      'Make every moment click',
      Color(0xFFF5F0FF),
      Color(0xFFE2DCF0),
      Color(0xFF7E6795),
      Icons.watch_later_outlined,
    ),
    WorldStyle(
      'Rooftop Carnival',
      'Take the wonderfully scenic route',
      Color(0xFFECF8FD),
      Color(0xFFD7EAF0),
      Color(0xFF4A8191),
      Icons.festival_outlined,
    ),
    WorldStyle(
      'Grand Contraption',
      'Bring all your little ideas together',
      Color(0xFFF1F2FB),
      Color(0xFFE2E0ED),
      Color(0xFF656A99),
      Icons.auto_awesome_outlined,
    ),
  ];
  static WorldStyle forIndex(int index) => all[index.clamp(0, all.length - 1)];
}

/// Decorative scenery is deliberately low contrast and never a collision prop.
/// The same artwork is used for world postcards and the board behind the pieces.
class WorldScenery extends CustomPainter {
  final int world;
  final double time;
  const WorldScenery(this.world, {this.time = 0});
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 400, size.height / 520);
    final style = WorldStyle.forIndex(world);
    const rect = Rect.fromLTWH(0, 0, 400, 520);
    c.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.paper, style.wash],
        ).createShader(rect),
    );
    final soft = style.accent.withValues(alpha: .12);
    final pen = Paint()
      ..color = soft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var x = 18.0; x < 400; x += 26) {
      for (var y = 22.0; y < 500; y += 26) {
        c.drawCircle(
          Offset(x, y),
          .65,
          Paint()..color = style.accent.withValues(alpha: .1),
        );
      }
    }
    switch (world) {
      case 1:
        // Greenhouse glazing and foliage framing the play area.
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(240, 35, 140, 210),
            const Radius.circular(70),
          ),
          pen,
        );
        c.drawLine(const Offset(310, 35), const Offset(310, 245), pen);
        c.drawLine(const Offset(244, 132), const Offset(376, 132), pen);
        for (final x in [18.0, 382.0]) {
          final vine = Path()
            ..moveTo(x, 500)
            ..quadraticBezierTo(x + math.sin(time * .4) * 8, 430, x, 350);
          c.drawPath(vine, pen);
          for (var i = 0; i < 5; i++) {
            c.save();
            c.translate(x, 475 - i * 24);
            c.rotate((i.isEven ? 1 : -1) * .7);
            c.drawOval(
              const Rect.fromLTWH(-7, -20, 14, 30),
              Paint()..color = soft,
            );
            c.restore();
          }
        }
      case 2:
        for (var i = 0; i < 3; i++) {
          final x = 260 + i * 48.0;
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, 24, 32, 80 + i * 15),
              const Radius.circular(4),
            ),
            pen,
          );
          c.drawCircle(Offset(x + 16, 42), 5, Paint()..color = soft);
        }
        for (var i = 0; i < 9; i++) {
          final x = 18 + i * 46.0;
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, 466, 27, 27),
              const Radius.circular(4),
            ),
            Paint()..color = soft,
          );
          c.drawCircle(Offset(x + 13, 480), 4, Paint()..color = style.paper);
        }
      case 3:
        _gear(c, const Offset(352, 82), 42, time * .12, soft);
        _gear(c, const Offset(290, 46), 29, -time * .18, soft);
        c.drawCircle(const Offset(42, 430), 30, pen);
        final a = time * .2;
        c.drawLine(
          const Offset(42, 430),
          Offset(42 + math.sin(a) * 20, 430 - math.cos(a) * 20),
          pen,
        );
        c.drawLine(const Offset(42, 430), const Offset(29, 416), pen);
      case 4:
        _cloud(c, const Offset(315, 80), soft);
        _cloud(c, Offset(55 + math.sin(time * .12) * 6, 170), soft);
        final wire = Path()
          ..moveTo(0, 36)
          ..quadraticBezierTo(200, 92, 400, 36);
        c.drawPath(wire, pen);
        for (var i = 0; i < 9; i++) {
          final x = 20 + i * 45.0;
          final y = 37 + 27 * math.sin(x / 400 * math.pi);
          c.drawPath(
            Path()
              ..moveTo(x, y)
              ..lineTo(x + 18, y + 2)
              ..lineTo(x + 9, y + 23)
              ..close(),
            Paint()
              ..color = [
                MayhemColors.coral,
                MayhemColors.gold,
                MayhemColors.teal,
              ][i % 3].withValues(alpha: .19),
          );
        }
        for (var i = 0; i < 7; i++) {
          c.drawRect(
            Rect.fromLTWH(i * 65, 480 - (i % 3) * 9, 58, 40),
            Paint()..color = soft,
          );
        }
      case 5:
        for (var i = 0; i < 22; i++) {
          final x = (i * 73 + 29) % 400.0;
          final y = (i * 97 + 37) % 450.0;
          final r = 1.5 + (math.sin(time * .5 + i) + 1) * .6;
          c.drawCircle(
            Offset(x, y),
            r,
            Paint()..color = style.accent.withValues(alpha: .2),
          );
        }
        c.drawCircle(
          const Offset(340, 66),
          28,
          Paint()..color = Colors.white.withValues(alpha: .35),
        );
        _gear(c, const Offset(26, 455), 32, time * .12, soft);
        _gear(c, const Offset(373, 454), 39, -time * .12, soft);
      default:
        final sunlight = Path()
          ..moveTo(250, 0)
          ..lineTo(340, 0)
          ..lineTo(125, 520)
          ..lineTo(20, 520)
          ..close();
        c.drawPath(
          sunlight,
          Paint()..color = Colors.white.withValues(alpha: .2),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(282, 55, 94, 70),
            const Radius.circular(6),
          ),
          pen,
        );
        for (var i = 0; i < 4; i++) {
          c.drawCircle(Offset(296 + i * 22, 69), 2, Paint()..color = soft);
        }
    }
    c.drawRect(
      const Rect.fromLTWH(0, 503, 400, 17),
      Paint()..color = style.accent.withValues(alpha: .16),
    );
    c.drawLine(
      const Offset(0, 503),
      const Offset(400, 503),
      Paint()
        ..color = Colors.white.withValues(alpha: .45)
        ..strokeWidth = 3,
    );
    c.restore();
  }

  void _gear(Canvas c, Offset p, double r, double a, Color color) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(a);
    final pen = Paint()..color = color;
    for (var i = 0; i < 12; i++) {
      c.rotate(math.pi / 6);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-5, -r - 5, 10, 13),
          const Radius.circular(2),
        ),
        pen,
      );
    }
    c.drawCircle(Offset.zero, r, pen);
    c.drawCircle(
      Offset.zero,
      r * .62,
      Paint()..color = WorldStyle.forIndex(world).paper,
    );
    c.drawCircle(Offset.zero, r * .14, pen);
    c.restore();
  }

  void _cloud(Canvas c, Offset p, Color color) {
    c.drawOval(
      Rect.fromCenter(center: p, width: 76, height: 24),
      Paint()..color = color,
    );
    c.drawCircle(p - const Offset(5, 10), 19, Paint()..color = color);
    c.drawCircle(p + const Offset(20, -5), 13, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant WorldScenery oldDelegate) =>
      oldDelegate.world != world || oldDelegate.time != time;
}
