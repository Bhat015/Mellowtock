import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../game/game.dart';
import '../../services/app_services.dart';
import '../../services/progress.dart';
import '../palette.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'geometry.dart';
import 'painters.dart';
import 'puzzle_screen.dart';

/// The lid closes, Tuck stamps it, and the result panel rises.
class FinishLayer extends StatelessWidget {
  const FinishLayer({
    super.key,
    required this.animation,
    required this.geometry,
    required this.style,
    required this.reducedMotion,
    required this.result,
    required this.panelArea,
    required this.title,
    required this.level,
    required this.dayKey,
    required this.services,
  });

  final Animation<double> animation;
  final BoxGeometry geometry;
  final RoomStyle style;
  final bool reducedMotion;
  final TuckResult? result;
  final Rect panelArea;
  final String title;
  final Level level;
  final String? dayKey;
  final AppServices services;

  double _iv(double t, double a, double b, [Curve curve = Curves.linear]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final lid = geometry.outer.inflate(geometry.cell * .06);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final rm = reducedMotion;
        final lidIn = rm ? _iv(t, 0, .15) : _iv(t, 0, .27, Curves.easeOutBack);
        final lidFade = rm ? lidIn : _iv(t, 0, .08);
        final stamp = rm ? _iv(t, .15, .3) : _iv(t, .36, .52, Curves.easeOutBack);
        final star = rm ? _iv(t, .3, .4) : _iv(t, .52, .66, Curves.elasticOut);
        final panel = rm ? _iv(t, .3, .45) : _iv(t, .5, .8, Curves.easeOutCubic);
        final neat = result?.neat ?? false;
        final stampSize = math.min(lid.width * .62, 230.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Lid.
            Positioned.fromRect(
              rect: lid,
              child: IgnorePointer(
                child: Opacity(
                  opacity: lidFade,
                  child: Transform.translate(
                    offset: Offset(0, rm ? 0 : -(1 - lidIn) * lid.height * .9),
                    child: Transform.rotate(
                      angle: rm ? 0 : (1 - lidIn) * -.08,
                      child: CustomPaint(painter: LidPainter(style)),
                    ),
                  ),
                ),
              ),
            ),
            // Stamp.
            if (stamp > 0)
              Positioned(
                left: lid.center.dx - stampSize / 2,
                top: lid.center.dy - stampSize * .22,
                width: stampSize,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: stamp.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: rm ? 1 : 1 + (1 - stamp) * 1.2,
                      child: Transform.rotate(angle: -.12, child: _Stamp(size: stampSize)),
                    ),
                  ),
                ),
              ),
            if (neat && star > 0)
              Positioned(
                left: lid.center.dx + stampSize * .36,
                top: lid.center.dy - stampSize * .46,
                child: IgnorePointer(
                  child: Transform.scale(
                    scale: star,
                    child: Transform.rotate(angle: .2, child: const _NeatStar(size: 58)),
                  ),
                ),
              ),
            // Result panel.
            if (panel > 0)
              Positioned(
                left: panelArea.left + 12,
                right: 12,
                bottom: 8 - (1 - panel) * panelArea.height,
                child: Opacity(
                  opacity: panel,
                  child: _ResultPanel(title: title, result: result, level: level, dayKey: dayKey, services: services, style: style),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: size * .04, horizontal: size * .06),
      decoration: BoxDecoration(
        color: const Color(0xF2FFF8EE),
        borderRadius: BorderRadius.circular(size * .09),
        border: Border.all(color: TT.coral, width: size * .028),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: FittedBox(
        child: Text(
          'Tucked!',
          style: TextStyle(fontFamily: display, fontWeight: FontWeight.w700, fontSize: size * .25, color: TT.coral, letterSpacing: 1),
        ),
      ),
    );
  }
}

class _NeatStar extends StatelessWidget {
  const _NeatStar({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Icon(Icons.star_rounded, size: size + 10, color: Colors.white),
      Icon(Icons.star_rounded, size: size, color: TT.star),
      Positioned(top: size * .28, left: size * .38, child: Container(width: size * .12, height: size * .12, decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle))),
    ],
  );
}

class _ResultPanel extends StatefulWidget {
  const _ResultPanel({
    required this.title,
    required this.result,
    required this.level,
    required this.dayKey,
    required this.services,
    required this.style,
  });
  final String title;
  final TuckResult? result;
  final Level level;
  final String? dayKey;
  final AppServices services;
  final RoomStyle style;

  @override
  State<_ResultPanel> createState() => _ResultPanelState();
}

class _ResultPanelState extends State<_ResultPanel> {
  bool _busy = false;

  AppServices get s => widget.services;

  Level? _nextLevel() {
    final l = widget.level;
    if (widget.dayKey != null || l.room < 0) return null;
    if (l.number < boxesPerRoom && s.progress.openBoxes(l.room).contains(l.number + 1)) {
      return s.catalog.box(l.room, l.number + 1);
    }
    final id = s.progress.nextBoxId();
    return id == null ? null : s.catalog.byId(id);
  }

  Future<void> _go({required bool next}) async {
    if (_busy) return;
    setState(() => _busy = true);
    s.feel.play('tap');
    // The only ad moment: moving on to the next campaign box after a new win.
    // Leaving to the shelf or home, Daily Tuck and replays never show an ad.
    if (next && widget.dayKey == null) {
      await s.monetization.beforeNextLevel(firstCompletion: widget.result?.firstTime ?? false);
    }
    if (!mounted) return;
    final target = next ? _nextLevel() : null;
    final nav = Navigator.of(context);
    if (target == null) {
      nav.pop();
      return;
    }
    await nav.pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => PuzzleScreen(services: s, level: target),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final theme = Theme.of(context).textTheme;
    final daily = widget.dayKey != null;
    final chips = <Widget>[];
    if (r != null) {
      if (r.hintEarned) chips.add(const _Chip(icon: Icons.lightbulb_rounded, text: '+1 hint', color: Color(0xFFFFF0C4)));
      if (daily && r.streak > 1) chips.add(_Chip(icon: Icons.wb_sunny_rounded, text: '${r.streak}-day streak', color: const Color(0xFFFFE3D6)));
      if (r.roomFinished) chips.add(_Chip(icon: Icons.emoji_events_rounded, text: '${rooms[widget.level.room].name} done!', color: const Color(0xFFE3F0DA)));
      if (r.roomOpened != null) chips.add(_Chip(icon: Icons.lock_open_rounded, text: '${rooms[r.roomOpened!].name} is open', color: const Color(0xFFDDE9F7)));
    }
    final neatLine = r == null
        ? ''
        : r.newNeat
        ? 'Neat! You did it without a hint.'
        : r.neat
        ? 'Neat star kept.'
        : 'Tucked with a hint. Try it again for a Neat star.';
    final hasNext = !daily && _nextLevel() != null;
    return Material(
      color: TT.card,
      borderRadius: BorderRadius.circular(28),
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: TT.line, width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 18, offset: const Offset(0, 6))],
        ),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        child: Builder(
          builder: (context) {
            final compact = MediaQuery.sizeOf(context).height < 700;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    TuckView(pose: TuckPose.cheer, size: compact ? 58 : 76),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(widget.title, style: compact ? theme.titleLarge : theme.headlineSmall),
                          const SizedBox(height: 4),
                          Text(neatLine, style: theme.bodyMedium?.copyWith(color: TT.inkSoft)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (chips.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Wrap(spacing: 8, runSpacing: 6, alignment: WrapAlignment.center, children: chips),
                  ),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PillButton(
                        label: daily ? 'Home' : 'Shelf',
                        icon: daily ? Icons.home_rounded : Icons.grid_view_rounded,
                        onTap: _busy ? null : () => _go(next: false),
                        expand: true,
                      ),
                    ),
                    if (hasNext) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: PillButton(
                          label: 'Next box',
                          icon: Icons.arrow_forward_rounded,
                          color: TT.sageDeep,
                          textColor: Colors.white,
                          big: !compact,
                          onTap: _busy ? null : () => _go(next: true),
                          expand: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: TT.ink),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontFamily: body, fontWeight: FontWeight.w700, fontSize: 13.5, color: TT.ink)),
      ],
    ),
  );
}
