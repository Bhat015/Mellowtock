import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../game/game.dart';
import '../palette.dart';
import 'painters.dart';

/// An item's artwork on its felt footprint, drawn upright (rotation 0).
class PieceArt extends StatelessWidget {
  const PieceArt({
    super.key,
    required this.kind,
    required this.cell,
    this.zone = 0,
    this.lifted = false,
    this.glow = 0,
    this.selected = false,
    this.pairColor,
    this.pinned = false,
  });

  final String kind;
  final double cell;
  final int zone;
  final bool lifted;
  final double glow;
  final bool selected;
  final Color? pairColor;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    final shape = orientationsOf(kind)[0];
    final item = itemById[kind]!;
    final w = shape.width * cell, h = shape.height * cell;
    final badge = math.max(14.0, cell * .34);
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: PadPainter(
                kind: kind,
                cell: cell,
                tint: Color(item.tint),
                zone: zone,
                lifted: lifted,
                glow: glow,
                selected: selected,
              ),
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'assets/items/$kind.png',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
          if (item.upright)
            Positioned(
              right: -badge * .18,
              top: -badge * .18,
              child: _Badge(size: badge, color: TT.sageDeep, child: Icon(Icons.arrow_upward_rounded, size: badge * .72, color: Colors.white)),
            ),
          if (pairColor != null)
            Positioned(
              left: -badge * .15,
              bottom: -badge * .15,
              child: _Badge(size: badge, color: Colors.white, child: Icon(Icons.favorite_rounded, size: badge * .7, color: pairColor)),
            ),
          if (pinned)
            Positioned(
              left: (shape.cells.first.x + .5) * cell - badge * .4,
              top: (shape.cells.first.y + .5) * cell - badge * .55,
              child: CustomPaint(size: Size(badge * .8, badge * 1.1), painter: _PinPainter()),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.size, required this.color, required this.child});
  final double size;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: math.max(1.5, size * .09)),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 3, offset: const Offset(0, 1))],
    ),
    alignment: Alignment.center,
    child: child,
  );
}

class _PinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final head = Offset(w / 2, w / 2);
    canvas.drawLine(head, Offset(w / 2, size.height), Paint()..color = const Color(0xFF8C8C8C)..strokeWidth = w * .12..strokeCap = StrokeCap.round);
    canvas.drawCircle(head + Offset(0, w * .06), w * .42, Paint()..color = Colors.black.withValues(alpha: .25));
    canvas.drawCircle(head, w * .42, Paint()..color = TT.coral);
    canvas.drawCircle(head - Offset(w * .12, w * .12), w * .13, Paint()..color = Colors.white.withValues(alpha: .7));
  }

  @override
  bool shouldRepaint(_PinPainter old) => false;
}

/// The felt footprint: exactly the squares an item covers.
class PadPainter extends CustomPainter {
  PadPainter({
    required this.kind,
    required this.cell,
    required this.tint,
    this.zone = 0,
    this.lifted = false,
    this.glow = 0,
    this.selected = false,
  });

  final String kind;
  final double cell;
  final Color tint;
  final int zone;
  final bool lifted;
  final double glow;
  final bool selected;

  static Path footprint(String kind, double cell, {double inset = .05}) {
    final shape = orientationsOf(kind)[0];
    final cells = shape.cells.toSet();
    final path = Path();
    final i = cell * inset;
    final r = Radius.circular(cell * .2);
    for (final c in shape.cells) {
      final rect = Rect.fromLTWH(c.x * cell + i, c.y * cell + i, cell - 2 * i, cell - 2 * i);
      path.addRRect(RRect.fromRectAndRadius(rect, r));
      if (cells.contains(Cell(c.x + 1, c.y))) {
        path.addRect(Rect.fromLTRB(rect.right - cell * .25, rect.top, rect.right + 2 * i + cell * .25, rect.bottom));
      }
      if (cells.contains(Cell(c.x, c.y + 1))) {
        path.addRect(Rect.fromLTRB(rect.left, rect.bottom - cell * .25, rect.right, rect.bottom + 2 * i + cell * .25));
      }
    }
    return path;
  }

  /// The same footprint as one merged outline (for strokes without seams).
  static Path unionFootprint(String kind, double cell, {double inset = .05}) {
    final shape = orientationsOf(kind)[0];
    final i = cell * inset;
    Path? out;
    for (final c in shape.cells) {
      final p = Path()..addRect(Rect.fromLTWH(c.x * cell + i, c.y * cell + i, cell - 2 * i, cell - 2 * i));
      out = out == null ? p : Path.combine(PathOperation.union, out, p);
    }
    // Close the inset gaps between neighbouring squares.
    final cells = shape.cells.toSet();
    for (final c in shape.cells) {
      if (cells.contains(Cell(c.x + 1, c.y))) {
        out = Path.combine(PathOperation.union, out!, Path()..addRect(Rect.fromLTWH((c.x + 1) * cell - i - 1, c.y * cell + i, 2 * i + 2, cell - 2 * i)));
      }
      if (cells.contains(Cell(c.x, c.y + 1))) {
        out = Path.combine(PathOperation.union, out!, Path()..addRect(Rect.fromLTWH(c.x * cell + i, (c.y + 1) * cell - i - 1, cell - 2 * i, 2 * i + 2)));
      }
    }
    return out ?? Path();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = footprint(kind, cell);
    if (lifted) {
      canvas.drawPath(
        path.shift(Offset(0, cell * .1)),
        Paint()
          ..color = Colors.black.withValues(alpha: .28)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * .14),
      );
    }
    if (glow > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = TT.star.withValues(alpha: .35 + .45 * glow)
          ..style = PaintingStyle.stroke
          ..strokeWidth = cell * (.1 + .08 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * .05),
      );
    }
    final zs = zoneStyles[zone];
    final base = zs?.color ?? tint;
    // A darker rim under the pad gives it a soft felt edge without seams.
    canvas.drawPath(path.shift(Offset(0, cell * .035)), Paint()..color = Color.lerp(base, Colors.black, .2)!);
    if (zs != null) {
      canvas.save();
      canvas.clipPath(path);
      for (final c in orientationsOf(kind)[0].cells) {
        paintZoneCell(canvas, Rect.fromLTWH(c.x * cell, c.y * cell, cell, cell), zs, cell);
      }
      canvas.restore();
    } else {
      canvas.drawPath(path, Paint()..color = tint);
    }
    if (selected) {
      canvas.drawPath(
        unionFootprint(kind, cell, inset: -.02),
        Paint()
          ..color = TT.sageDeep
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2.5, cell * .07),
      );
    }
  }

  @override
  bool shouldRepaint(PadPainter old) =>
      old.kind != kind ||
      old.cell != cell ||
      old.zone != zone ||
      old.lifted != lifted ||
      old.glow != glow ||
      old.selected != selected ||
      old.tint != tint;
}

/// Only the item's own squares (plus a margin) catch touches.
class _ShapeHit extends CustomPainter {
  _ShapeHit(this.kind, this.cell, this.margin);
  final String kind;
  final double cell;
  final double margin;

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool hitTest(Offset position) {
    final p = position - Offset(margin, margin);
    for (final c in orientationsOf(kind)[0].cells) {
      final r = Rect.fromLTWH(c.x * cell, c.y * cell, cell, cell).inflate(margin);
      if (r.contains(p)) return true;
    }
    return false;
  }

  @override
  bool shouldRepaint(_ShapeHit old) => false;
}

/// An item on the board or in the tray, with springy movement and gestures.
class PieceView extends StatefulWidget {
  const PieceView({
    super.key,
    required this.kind,
    required this.center,
    required this.cell,
    required this.turns,
    this.zone = 0,
    this.dragging = false,
    this.reducedMotion = false,
    this.glow = 0,
    this.glowPulse,
    this.selected = false,
    this.pairColor,
    this.pinned = false,
    this.hitMargin = 0,
    this.pulse = 0,
    this.wiggle = 0,
    this.onTap,
    this.onPanStart,
    this.onPanUpdate,
    this.onPanEnd,
    this.onPanCancel,
    this.semanticLabel,
  });

  final String kind;
  final Offset center;
  final double cell;
  final int turns;
  final int zone;
  final bool dragging;
  final bool reducedMotion;
  final double glow;
  final Animation<double>? glowPulse;
  final bool selected;
  final Color? pairColor;
  final bool pinned;
  final double hitMargin;
  final int pulse;
  final int wiggle;
  final VoidCallback? onTap;
  final GestureDragStartCallback? onPanStart;
  final GestureDragUpdateCallback? onPanUpdate;
  final GestureDragEndCallback? onPanEnd;
  final VoidCallback? onPanCancel;
  final String? semanticLabel;

  @override
  State<PieceView> createState() => _PieceViewState();
}

class _PieceViewState extends State<PieceView> with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  late final AnimationController _wiggle = AnimationController(vsync: this, duration: const Duration(milliseconds: 460));

  @override
  void didUpdateWidget(PieceView old) {
    super.didUpdateWidget(old);
    if (widget.reducedMotion) return;
    if (widget.pulse != old.pulse) _pulse.forward(from: 0);
    if (widget.wiggle != old.wiggle) _wiggle.forward(from: 0);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _wiggle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rm = widget.reducedMotion;
    return TweenAnimationBuilder<Offset>(
      tween: Tween(end: widget.center),
      duration: widget.dragging ? Duration.zero : Duration(milliseconds: rm ? 120 : 300),
      curve: widget.dragging ? Curves.linear : (rm ? Curves.easeOut : Curves.easeOutBack),
      builder: (context, pos, _) => TweenAnimationBuilder<double>(
        tween: Tween(end: widget.cell),
        duration: Duration(milliseconds: rm ? 80 : 180),
        curve: Curves.easeOutCubic,
        builder: (context, cell, _) => TweenAnimationBuilder<double>(
          tween: Tween(end: widget.turns.toDouble()),
          duration: Duration(milliseconds: rm ? 90 : 260),
          curve: rm ? Curves.easeOut : Curves.easeOutBack,
          builder: (context, turns, _) => _place(pos, cell, turns),
        ),
      ),
    );
  }

  Widget _place(Offset pos, double cell, double turns) {
    final shape = orientationsOf(widget.kind)[0];
    final m = widget.hitMargin;
    final side = math.max(shape.width, shape.height) * cell + 2 * m;
    final interactive = widget.onTap != null || widget.onPanStart != null;
    PieceArt artFor(double glow) => PieceArt(
      kind: widget.kind,
      cell: cell,
      zone: widget.zone,
      lifted: widget.dragging,
      glow: glow,
      selected: widget.selected,
      pairColor: widget.pairColor,
      pinned: widget.pinned,
    );
    final pulseAnim = widget.glowPulse;
    final Widget art = widget.glow > 0 && pulseAnim != null
        ? AnimatedBuilder(
            animation: pulseAnim,
            builder: (context, _) => artFor(widget.glow * (.45 + .55 * (.5 + .5 * math.sin(pulseAnim.value * math.pi * 4)))),
          )
        : artFor(widget.glow);
    Widget content = Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(padding: EdgeInsets.all(m), child: IgnorePointer(child: art)),
        if (interactive)
          Positioned.fill(
            child: GestureDetector(
              dragStartBehavior: DragStartBehavior.down,
              onTap: widget.onTap,
              onPanStart: widget.onPanStart,
              onPanUpdate: widget.onPanUpdate,
              onPanEnd: widget.onPanEnd,
              onPanCancel: widget.onPanCancel,
              child: CustomPaint(painter: _ShapeHit(widget.kind, cell, m)),
            ),
          ),
      ],
    );
    content = AnimatedBuilder(
      animation: Listenable.merge([_pulse, _wiggle]),
      child: content,
      builder: (context, child) {
        final p = _pulse.isAnimating ? math.sin(_pulse.value * math.pi) : 0.0;
        final w = _wiggle.isAnimating ? math.sin(_wiggle.value * math.pi * 5) * (1 - _wiggle.value) * .16 : 0.0;
        return Transform.rotate(
          angle: turns * math.pi / 2 + w,
          child: Transform.scale(scale: 1 + .08 * p, child: child),
        );
      },
    );
    if (widget.semanticLabel != null) {
      content = Semantics(container: true, label: widget.semanticLabel, button: interactive, onTap: widget.onTap, child: content);
    }
    return Positioned(
      left: pos.dx - side / 2,
      top: pos.dy - side / 2,
      width: side,
      height: side,
      child: Center(child: content),
    );
  }
}
