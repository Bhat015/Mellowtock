import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../palette.dart';
import '../theme.dart';

enum TuckPose { peek, point, cheer, sleep }

/// Tuck the dormouse, with a gentle idle bob.
class TuckView extends StatelessWidget {
  const TuckView({super.key, required this.pose, required this.size, this.bob, this.reducedMotion = false});
  final TuckPose pose;
  final double size;
  final Animation<double>? bob;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final image = AnimatedSwitcher(
      duration: Duration(milliseconds: reducedMotion ? 0 : 220),
      transitionBuilder: (child, a) => ScaleTransition(
        scale: Tween(begin: .85, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
        child: FadeTransition(opacity: a, child: child),
      ),
      child: Image.asset(
        'assets/tuck/tuck_${pose.name}.png',
        key: ValueKey(pose),
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
    final b = bob;
    if (b == null || reducedMotion) return image;
    return AnimatedBuilder(
      animation: b,
      child: image,
      builder: (context, child) {
        final v = math.sin(b.value * math.pi * 2);
        return Transform.translate(offset: Offset(0, v * size * .02), child: Transform.scale(scaleY: 1 + v * .012, alignment: Alignment.bottomCenter, child: child));
      },
    );
  }
}

/// A soft, round, paper button for the top bar.
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.icon, required this.onTap, required this.label, this.color, this.badge});
  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final Color? color;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: color ?? TT.card,
              shape: const CircleBorder(side: BorderSide(color: TT.line, width: 1.5)),
              elevation: 0,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(width: 48, height: 48, child: Icon(icon, color: TT.ink, size: 24)),
              ),
            ),
            if (badge != null) Positioned(right: -4, top: -4, child: ExcludeSemantics(child: badge!)),
          ],
        ),
      ),
    );
  }
}

/// A chunky pill button with a soft 3D base.
class PillButton extends StatefulWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = TT.card,
    this.textColor = TT.ink,
    this.big = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final bool big;
  final bool expand;

  @override
  State<PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<PillButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final h = widget.big ? 60.0 : 48.0;
    final base = Color.lerp(widget.color, Colors.black, widget.color == TT.card ? .12 : .22)!;
    final lift = _down ? 1.0 : 4.0;
    final child = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: widget.big ? 26 : 21, color: widget.textColor),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w600,
              fontSize: widget.big ? 21 : 16,
              color: widget.textColor,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : .45,
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapCancel: () => setState(() => _down = false),
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTap: widget.onTap,
          child: SizedBox(
            height: h + 4,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: h,
                  child: DecoratedBox(decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(h / 2.4))),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 70),
                  left: 0,
                  right: 0,
                  top: 4 - lift,
                  height: h,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: widget.big ? 22 : 14),
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(h / 2.4),
                      border: widget.color == TT.card ? Border.all(color: TT.line, width: 1.5) : null,
                    ),
                    alignment: Alignment.center,
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded speech bubble from Tuck.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.text, this.tailRight = true});
  final String text;
  final bool tailRight;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BubblePainter(tailRight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Text(text, style: const TextStyle(fontFamily: body, fontSize: 14.5, fontWeight: FontWeight.w600, color: TT.ink, height: 1.25)),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.tailRight);
  final bool tailRight;
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16));
    final tail = Path();
    final tx = tailRight ? size.width - 18 : 18.0;
    tail
      ..moveTo(tx - 9, size.height - 2)
      ..lineTo(tx + (tailRight ? 12 : -12), size.height + 11)
      ..lineTo(tx + 7, size.height - 2)
      ..close();
    final shape = Path()
      ..addRRect(r)
      ..addPath(tail, Offset.zero);
    canvas.drawPath(shape.shift(const Offset(0, 2)), Paint()..color = Colors.black.withValues(alpha: .1));
    canvas.drawPath(shape, Paint()..color = Colors.white);
    canvas.drawRRect(r, Paint()..color = TT.line..style = PaintingStyle.stroke..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.tailRight != tailRight;
}

/// A small round count badge (e.g. hints left).
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key, this.color = TT.coral});
  final int count;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(11), border: Border.all(color: Colors.white, width: 2)),
    alignment: Alignment.center,
    child: Text('$count', style: const TextStyle(fontFamily: display, fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
  );
}

/// Item artwork at a given square size (no footprint), for decoration.
class ItemSprite extends StatelessWidget {
  const ItemSprite(this.kind, {super.key, required this.cellSize, this.turns = 0});
  final String kind;
  final double cellSize;
  final int turns;
  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: turns,
      child: Image.asset('assets/items/$kind.png', height: null, width: null, scale: 168 / cellSize, filterQuality: FilterQuality.medium, excludeFromSemantics: true),
    );
  }
}
