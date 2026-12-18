import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'game.dart';
import 'water.dart';

/// Sample fast swipes as a polyline, emitting at most one stop per pad entry.
/// There is no speed threshold or requirement to keep touching the glass.
class PondSurface extends StatefulWidget {
  const PondSurface({
    super.key,
    required this.pond,
    required this.route,
    required this.clock,
    required this.beat,
    required this.hint,
    required this.still,
    required this.choose,
  });

  final Pond pond;
  final List<int> route;
  final ValueNotifier<double> clock;
  final double? Function() beat;
  final int? hint;
  final bool still;
  final ValueChanged<int> choose;

  @override
  State<PondSurface> createState() => _PondSurfaceState();
}

class _PondSurfaceState extends State<PondSurface> {
  Offset? finger;
  int? pointer;
  int? hovered;

  void stop(PointerEvent e) {
    if (!mounted || pointer != e.pointer) return;
    setState(() {
      pointer = hovered = null;
      finger = null;
    });
  }

  int? hit(Offset at, Size s) {
    int? closest;
    double radius = finger == null ? max(24, s.width * .084) : s.width * .069;
    for (final (i, pad) in widget.pond.pads.indexed) {
      final d = (at - position(pad, s)).distance;
      if (d < radius) {
        radius = d;
        closest = i;
      }
    }
    return closest;
  }

  void trace(PointerEvent e, Size size) {
    if (!mounted ||
        widget.beat() != null ||
        (e is! PointerDownEvent && e.pointer != pointer) ||
        (pointer != null && e.pointer != pointer)) {
      return;
    }
    pointer = e.pointer;
    final point = e.localPosition;
    final previous = finger ?? point;
    final steps = ((point - previous).distance / 7).ceil().clamp(1, 100);
    for (int i = 1; i <= steps; i++) {
      final index = hit(Offset.lerp(previous, point, i / steps)!, size);
      if (hovered == index) continue;
      hovered = index;
      if (index != null) widget.choose(index);
    }
    setState(() => finger = point);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = box.biggest;
      final p = widget.pond;
      final solved = widget.beat() != null;
      Widget target(Offset center, String label, [VoidCallback? tap]) =>
          Positioned(
            left: center.dx - 24,
            top: center.dy - 24,
            width: 48,
            height: 48,
            child: Semantics(
              container: true,
              label: label,
              button: tap != null,
              onTap: tap,
            ),
          );
      return RawGestureDetector(
        gestures: {
          EagerGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                EagerGestureRecognizer.new,
                (_) {},
              ),
        },
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => trace(e, s),
          onPointerMove: (e) => trace(e, s),
          onPointerUp: stop,
          onPointerCancel: stop,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              RepaintBoundary(
                child: ValueListenableBuilder<double>(
                  valueListenable: widget.clock,
                  builder: (context, t, _) => WaterScene(
                    time: t,
                    pond: p,
                    route: widget.route,
                    hint: widget.hint,
                    finger: finger,
                    beat: widget.beat(),
                    still: widget.still,
                  ),
                ),
              ),
              if (!solved) ...[
                for (final (i, pad) in p.pads.indexed)
                  target(
                    position(pad, s),
                    [
                      'Lily ${i + 1}',
                      if (p.flowers.contains(i)) 'pink lotus',
                      if (widget.route.firstOrNull == i)
                        'start'
                      else if (widget.route.contains(i))
                        'visited',
                      if (widget.hint == i) 'hint',
                    ].join(', '),
                    () => widget.choose(i),
                  ),
                for (final fly in p.flies)
                  target(position(fly, s), 'Firefly, keep inside'),
                for (final moth in p.moths)
                  target(position(moth, s), 'Blue moth, keep outside'),
              ],
            ],
          ),
        ),
      );
    },
  );
}
