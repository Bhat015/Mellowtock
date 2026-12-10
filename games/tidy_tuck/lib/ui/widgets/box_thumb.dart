import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../game/game.dart';
import '../palette.dart';
import '../puzzle/geometry.dart';
import '../puzzle/painters.dart';

/// A small picture of a box: open (empty felt) or closed with its lid.
class BoxThumb extends StatelessWidget {
  const BoxThumb({super.key, required this.level, this.closed = false, this.dim = false});
  final Level level;
  final bool closed;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final style = styleForRoom(level.room);
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight;
        final cell = math.min(w / (level.width + .7), h / (level.height + .7));
        final origin = Offset((w - level.width * cell) / 2, (h - level.height * cell) / 2);
        final g = BoxGeometry(level, cell, origin);
        Widget child = CustomPaint(size: Size(w, h), painter: TuckBoxPainter(g, style));
        if (closed) {
          final lid = g.outer.inflate(cell * .06);
          child = Stack(
            children: [
              child,
              Positioned.fromRect(rect: lid, child: CustomPaint(painter: LidPainter(style))),
            ],
          );
        }
        if (dim) child = Opacity(opacity: .4, child: ColorFiltered(colorFilter: const ColorFilter.matrix(_grey), child: child));
        return child;
      },
    );
  }
}

const List<double> _grey = [
  .45, .45, .1, 0, 20, //
  .35, .55, .1, 0, 20,
  .35, .45, .2, 0, 20,
  0, 0, 0, 1, 0,
];
