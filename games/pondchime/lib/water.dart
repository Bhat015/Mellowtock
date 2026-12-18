import 'dart:math';
import 'package:flutter/material.dart';

import 'game.dart';

const cream = Color(0xfffff3ce);
const gold = Color(0xffffcf68);
const mint = Color(0xffaee5d0);
const ink = Color(0xff063e47);

Offset position(Point<double> p, Size size) =>
    Offset(p.x * size.width, p.y * size.height);

/// Painting and touch use the same normalized coordinates. The paper boat is
/// a separate layer, always upright, with its keel centered over the wake.
class WaterScene extends StatelessWidget {
  const WaterScene({
    super.key,
    required this.time,
    this.pond,
    this.route = const [],
    this.hint,
    this.finger,
    this.beat,
    this.still = false,
  });

  final double time;
  final Pond? pond;
  final List<int> route;
  final int? hint;
  final Offset? finger;
  final double? beat;
  final bool still;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final w = size.width;
      final board = pond;
      final home = board == null;
      final t = still ? 0.0 : time;
      final showBoat = home || beat != null || route.isNotEmpty;
      final boatWidth = home
          ? min(w * .54, size.height * .66)
          : (w * .15).clamp(38.0, 72.0);
      Offset boat = Offset(w * .50, size.height * .70);
      double heading = 0;
      if (board != null && route.isNotEmpty) {
        Offset stop(int i) =>
            position(board.pads[route[i % route.length]], size);
        if (beat case final b?) {
          final i = b.floor();
          final a = stop(i);
          final next = stop(i + 1);
          final f = still ? 0.0 : Curves.easeInOutSine.transform(b - i);
          boat = Offset.lerp(a, next, f)!;
          heading = (next.dx - a.dx).sign;
        } else {
          boat = stop(route.length - 1);
        }
      }
      return ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _Surface(t, board, route, hint, finger, beat),
              ),
            ),
            if (showBoat)
              Positioned(
                left: boat.dx - boatWidth / 2,
                top:
                    boat.dy -
                    boatWidth * (home ? .92 : .99) +
                    sin(t * 2.1) * (home ? 3 : 1.5),
                width: boatWidth,
                height: boatWidth,
                child: Transform.rotate(
                  angle: still ? 0 : .026 * sin(t * 1.9) + heading * .05,
                  child: Image.asset(
                    'assets/art/pip.webp',
                    gaplessPlayback: true,
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Surface extends CustomPainter {
  const _Surface(
    this.t,
    this.pond,
    this.route,
    this.hint,
    this.finger,
    this.beat,
  );
  final double t;
  final Pond? pond;
  final List<int> route;
  final int? hint;
  final Offset? finger;
  final double? beat;

  Paint fill(Color c) => Paint()..color = c;
  Paint line(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  Paint gradient(Rect r, List<Color> colors) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    ).createShader(r);

  void glow(Canvas c, Offset p, double radius, Color color) {
    c.drawCircle(
      p,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color,
            color.withValues(alpha: color.a * .45),
            color.withValues(alpha: 0),
          ],
          stops: const [0, .37, 1],
        ).createShader(Rect.fromCircle(center: p, radius: radius)),
    );
  }

  void spark(Canvas c, Offset p, double r, Color color) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final v = p + Offset.fromDirection(i * pi / 4, r * (i.isEven ? 1 : .31));
      if (i == 0) {
        path.moveTo(v.dx, v.dy);
      } else {
        path.lineTo(v.dx, v.dy);
      }
    }
    c.drawPath(path..close(), fill(color));
  }

  void rings(Canvas c, Offset p, double r, double seed) {
    for (int i = 0; i < 3; i++) {
      final phase = (t * .26 + seed + i / 3) % 1;
      final d = r * (1.03 + phase * .84);
      final box = Rect.fromCenter(center: p, width: d * 2, height: d * 1.35);
      final paint = line(mint.withValues(alpha: (1 - phase) * .48), 1.3);
      c.drawArc(box, .09 + phase * .23, 2.6, false, paint);
      c.drawArc(box, 3.04 + phase * .55, 2.6, false, paint);
    }
  }

  void lily(
    Canvas c,
    Offset p,
    double r,
    double angle, {
    bool selected = false,
    bool first = false,
    bool lotus = false,
    bool suggest = false,
    bool playing = false,
  }) {
    if (playing || selected || suggest) {
      glow(
        c,
        p,
        r * 2.3,
        (suggest ? cream : gold).withValues(alpha: playing ? .72 : .36),
      );
    }
    if (suggest || playing) {
      c.drawCircle(p, r * (1.38 + .11 * sin(t * 4)), line(cream, 2.6));
      spark(c, p - Offset(0, r * 1.63), r * .29, cream);
    }
    final circle = Rect.fromCircle(center: Offset.zero, radius: r);
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(1, .86);
    c.rotate(angle);
    final leaf = Path()
      ..moveTo(r * .09, 0)
      ..arcTo(circle, .20, pi * 2 - .40, false)
      ..close();
    c.drawPath(leaf.shift(Offset(1, r * .18)), fill(const Color(0x84112b39)));
    c.drawPath(
      leaf,
      gradient(
        circle,
        selected
            ? const [Color(0xfff9eb89), Color(0xffb3ce4e), Color(0xff56a458)]
            : const [Color(0xffb0ed8d), Color(0xff48b790), Color(0xff117d72)],
      ),
    );
    c.drawPath(
      leaf,
      line(selected ? const Color(0xffffdd82) : const Color(0xff77ce9a), 1.25),
    );
    c.drawArc(
      circle.deflate(1.4),
      3.65,
      1.35,
      false,
      line(const Color(0x9bfff6ae), 1.6),
    );
    for (int i = 1; i < 10; i++) {
      final v = Offset.fromDirection(i * pi / 5, r);
      c.drawLine(v * .08, v * .83, line(const Color(0x45629b4e), 1.3));
      c.drawLine(v * .08, v * .58, line(const Color(0x39fbffa8), .85));
    }
    c.restore();
    if (first) {
      c.drawOval(
        Rect.fromCenter(center: p, width: r * 2.36, height: r * 2.05),
        line(cream, 2.5),
      );
      spark(c, p + Offset(-r * .95, r * .65), r * .29, cream);
    }
    if (lotus) {
      blossom(c, p, r * .91);
    } else {
      final center = selected ? p : p + Offset(-.14 * r, -.13 * r);
      final d = selected ? r * .28 : r * .22;
      c.drawCircle(
        center + Offset(0, d * .22),
        d,
        fill(const Color(0x87085851)),
      );
      c.drawCircle(
        center,
        d,
        gradient(
          Rect.fromCircle(center: center, radius: d),
          selected
              ? const [Colors.white, gold]
              : const [Colors.white, Color(0xffb9f5ef), Color(0xff60bdb1)],
        ),
      );
      c.drawCircle(
        center - Offset(d * .26, d * .29),
        d * .36,
        fill(Colors.white),
      );
    }
  }

  void blossom(Canvas c, Offset p, double r) {
    c.save();
    c.translate(p.dx, p.dy - r * .12);
    c.scale(1, .86);
    for (final k in [1.0, .70]) {
      final d = k * r;
      final petal = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-.52 * d, -.39 * d, 0, -d)
        ..quadraticBezierTo(.52 * d, -.39 * d, 0, 0);
      final paint = gradient(
        petal.getBounds(),
        k == 1
            ? const [Color(0xffffe4d6), Color(0xffff8890), Color(0xffc84268)]
            : const [Color(0xfffff5c9), Color(0xffffbdab), Color(0xffed5767)],
      );
      c.rotate(.32);
      for (int i = 0; i < 9; i++) {
        c.rotate(2 * pi / 9);
        c.drawPath(petal, paint);
        c.drawPath(petal, line(const Color(0x77fff2cd), .7));
      }
    }
    c.drawCircle(Offset.zero, r * .23, fill(gold));
    for (int i = 0; i < 6; i++) {
      c.drawCircle(
        Offset.fromDirection(i * pi / 3, r * .2),
        r * .06,
        fill(cream),
      );
    }
    c.restore();
  }

  void bug(
    Canvas c,
    Offset p,
    double r, {
    bool moth = false,
    bool awake = false,
  }) {
    glow(
      c,
      p,
      r * 3.9,
      moth
          ? const Color(0x993a82dd)
          : Color.lerp(
              const Color(0x8cffac18),
              const Color(0xcfffcc22),
              .5 + .5 * sin(t * 3 + p.dx),
            )!,
    );
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(moth ? -.26 : .24);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.rotate(.08 * sin(5 * t + p.dx));
      if (moth) {
        final path = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(.45 * r, -1.19 * r, 1.54 * r, -1.14 * r)
          ..quadraticBezierTo(1.48 * r, .09 * r, r * .72, r * .14)
          ..quadraticBezierTo(1.00 * r, r * 1.25, 0, r * .52);
        c.drawPath(
          path,
          gradient(path.getBounds(), const [
            Color(0xffafffff),
            Color(0xff659dfa),
            Color(0xff585cd4),
          ]),
        );
        c.drawPath(path, line(const Color(0xffc7eeff), 1.15));
        c.drawCircle(
          Offset(.94 * r, -.61 * r),
          .17 * r,
          fill(const Color(0xff323f99)),
        );
      } else {
        final wing = Path()
          ..moveTo(0, 0)
          ..cubicTo(r * .18, -1.58 * r, 2.12 * r, -.61 * r, r * .73, -.14 * r)
          ..close();
        c.drawPath(wing, fill(const Color(0xe4fff1a3)));
        c.drawPath(wing, line(cream, 1));
      }
      c.restore();
    }
    c.drawOval(
      Rect.fromCenter(
        center: Offset(0, -.25 * r),
        width: .74 * r,
        height: r * 1.52,
      ),
      fill(moth ? const Color(0xff22285a) : const Color(0xff713c1b)),
    );
    if (!moth) {
      final light = Offset(0, .35 * r);
      glow(c, light, r * 1.65, const Color(0xffffbb00));
      c.drawCircle(light, r * .70, fill(const Color(0xffffd32a)));
      c.drawCircle(light, r * .49, fill(const Color(0xffffffcb)));
      if (awake) spark(c, Offset(r * 1.5, -r), r * .55, cream);
    }
    c.restore();
  }

  void chime(Canvas c, Offset at, double r, double angle, double alpha) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    final light = gold.withValues(alpha: alpha);
    glow(c, Offset.zero, r * 1.8, gold.withValues(alpha: .20 * alpha));
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * .85, height: r * .60),
      fill(light),
    );
    final stem = Path()
      ..moveTo(r * .34, 0)
      ..lineTo(r * .34, -r * 1.36)
      ..quadraticBezierTo(r * 1.19, -r * 1.21, r * .96, -r * .68);
    c.drawPath(stem, line(light, r * .19));
    c.restore();
  }

  void home(Canvas c, Size s) {
    final w = s.width;
    final h = s.height;
    Offset at(double x, double y) => Offset(w * x, h * y);
    final center = at(.50, .70);
    glow(c, at(.5, .48), w * .47, const Color(0x5c49cb9e));
    c.drawOval(
      Rect.fromCenter(center: center, width: w * .41, height: w * .075),
      fill(const Color(0x58012b38)),
    );
    c.save();
    c.translate(center.dx, center.dy);
    c.scale(1, .38);
    rings(c, Offset.zero, w * .235, .12);
    c.restore();
    lily(c, at(.15, .72), w * .092, .46, lotus: true);
    lily(c, at(.24, .82), w * .048, -1.0);
    lily(c, at(.86, .62), w * .063, -1.3);
    lily(c, at(.74, .85), w * .075, 2.73, lotus: true);
    lily(c, at(.10, .29), w * .046, .12);
    if (h > w * .7) {
      chime(c, at(.33, .22) + Offset(0, 4 * sin(t)), w * .043, -.24, .95);
      chime(c, at(.60, .15) + Offset(0, 4 * cos(t)), w * .033, .22, .82);
      spark(c, at(.70, .20), w * .014, cream);
    }
    for (int i = 0; i < 4; i++) {
      final spot = [at(.21, .43), at(.79, .25), at(.88, .46), at(.41, .88)][i];
      bug(
        c,
        spot + Offset(5 * cos(t + i), 5 * sin(t + i * 2)),
        w * (i.isEven ? .027 : .021),
      );
    }
  }

  @override
  void paint(Canvas c, Size size) {
    final w = size.width;
    final board = pond;
    for (int i = 0; i < 26; i++) {
      final p = Offset(
        ((i * 79 + 14) % 101) / 101 * w,
        ((i * 43 + 17) % 103) / 103 * size.height + 5 * sin(t + i),
      );
      final alpha = .29 + .18 * sin(t * 1.7 + i);
      if (i % 4 == 0) {
        spark(c, p, w * .009, cream.withValues(alpha: alpha));
      } else {
        c.drawCircle(
          p,
          .9 + (i % 3) * .42,
          fill(mint.withValues(alpha: alpha)),
        );
      }
    }
    if (board == null) {
      home(c, size);
      return;
    }
    Offset pad(int i) => position(board.pads[i], size);
    final r = (w * (board.pads.length < 6 ? .079 : .065)).clamp(15.0, 39.0);
    final done = beat != null;
    if (route.isNotEmpty) {
      final path = Path()..addPolygon(route.map(pad).toList(), done);
      if (done) c.drawPath(path, fill(const Color(0x29ffd858)));
      c.drawPath(path, line(const Color(0x55ffc235), 8));
      c.drawPath(path, line(gold, 3.6));
      c.drawPath(path, line(cream, 1.35));
      if (!done && finger != null) {
        c.drawLine(
          pad(route.last),
          finger!,
          line(const Color(0x9bfff6c4), 2.5),
        );
      }
    }
    for (int i = 0; i < board.pads.length; i++) {
      final p = pad(i);
      rings(c, p, r, i * .28);
      final selected = route.contains(i);
      final playing = done && route[beat!.floor() % route.length] == i;
      lily(
        c,
        p,
        r,
        i * 2.39 + .31,
        selected: selected,
        first: !done && route.firstOrNull == i,
        lotus: board.flowers.contains(i) || (done && selected),
        suggest: hint == i,
        playing: playing,
      );
    }
    if (done) {
      // The note dissolves over its own pad as the boat leaves it.
      final played = pad(route[beat!.floor() % route.length]);
      final f = t == 0 ? 0.0 : beat! % 1;
      final side = played.dx < w / 2 ? 1.0 : -1.0;
      chime(
        c,
        played + Offset(side * r * 1.37, -r * (.55 + f)),
        r * .61,
        side * .18,
        1 - f * .88,
      );
    }
    for (final fly in board.flies) {
      bug(c, position(fly, size), r * .48, awake: done);
    }
    for (final moth in board.moths) {
      bug(c, position(moth, size), r * .46, moth: true);
    }
  }

  @override
  bool shouldRepaint(_Surface old) =>
      old.t != t ||
      old.route != route ||
      old.finger != finger ||
      old.pond != pond ||
      old.hint != hint ||
      old.beat != beat;
}
