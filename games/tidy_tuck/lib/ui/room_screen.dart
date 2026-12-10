import 'package:flutter/material.dart';

import '../game/game.dart';
import '../services/app_services.dart';
import '../services/progress.dart';
import 'home_screen.dart';
import 'palette.dart';
import 'puzzle/puzzle_screen.dart';
import 'theme.dart';
import 'widgets/box_thumb.dart';
import 'widgets/common.dart';

/// A room's shelf: its 20 boxes, tucked, open or waiting.
class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key, required this.services, required this.room});
  final AppServices services;
  final int room;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);

  AppServices get s => widget.services;

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _play(Level level) async {
    s.feel.play('tap');
    await Navigator.of(context).push(fadeRoute(PuzzleScreen(services: s, level: level)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final room = rooms[widget.room];
    final style = roomStyles[widget.room];
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: style.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: s.progress,
          builder: (context, _) {
            final open = s.progress.openBoxes(widget.room);
            final tucked = s.progress.tuckedInRoom(widget.room);
            final neat = s.progress.neatInRoom(widget.room);
            final next = [for (var n = 1; n <= boxesPerRoom; n++) n].where((n) => open.contains(n) && !s.progress.isTucked(Progress.boxId(widget.room, n)));
            final firstNext = next.isEmpty ? null : next.first;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                        const Spacer(),
                        Icon(Icons.star_rounded, color: TT.star, size: 22),
                        const SizedBox(width: 4),
                        Text('$neat', style: theme.titleMedium),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ROOM ${widget.room + 1}', style: theme.labelMedium?.copyWith(color: style.accent, letterSpacing: 1.4)),
                        Text(room.name, style: theme.displaySmall),
                        const SizedBox(height: 4),
                        Text(room.blurb, style: theme.bodyLarge?.copyWith(color: TT.inkSoft)),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: tucked / boxesPerRoom,
                            minHeight: 12,
                            backgroundColor: Colors.white.withValues(alpha: .7),
                            valueColor: AlwaysStoppedAnimation(style.frame),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tucked == boxesPerRoom
                              ? 'Every box tucked. Lovely!'
                              : '$tucked of $boxesPerRoom tucked${widget.room + 1 < rooms.length && tucked < unlockThreshold ? ' · ${unlockThreshold - tucked} more opens the ${rooms[widget.room + 1].name}' : ''}',
                          style: theme.bodySmall?.copyWith(color: TT.inkSoft, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
                  sliver: SliverGrid.builder(
                    itemCount: boxesPerRoom,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 4, crossAxisSpacing: 4, childAspectRatio: .82),
                    itemBuilder: (context, i) {
                      final n = i + 1;
                      final level = s.catalog.box(widget.room, n);
                      final id = level.id;
                      final isTucked = s.progress.isTucked(id);
                      final isNeat = s.progress.isNeat(id);
                      final isOpen = open.contains(n);
                      final isNext = n == firstNext;
                      return _BoxTile(
                        n: n,
                        level: level,
                        tucked: isTucked,
                        neat: isNeat,
                        open: isOpen,
                        next: isNext,
                        started: !isTucked && s.progress.draft(id) != null,
                        pulse: _pulse,
                        reducedMotion: s.progress.reducedMotion,
                        style: style,
                        onTap: isOpen
                            ? () => _play(level)
                            : () {
                                s.feel.play('nope');
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tuck the boxes before this one to open it.')));
                              },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BoxTile extends StatelessWidget {
  const _BoxTile({
    required this.n,
    required this.level,
    required this.tucked,
    required this.neat,
    required this.open,
    required this.next,
    required this.started,
    required this.pulse,
    required this.reducedMotion,
    required this.style,
    required this.onTap,
  });
  final int n;
  final Level level;
  final bool tucked;
  final bool neat;
  final bool open;
  final bool next;
  final bool started;
  final Animation<double> pulse;
  final bool reducedMotion;
  final RoomStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = 'Box $n, ${tucked ? (neat ? 'tucked, neat' : 'tucked') : (open ? (started ? 'started' : 'open') : 'locked')}';
    Widget box = BoxThumb(level: level, closed: tucked || !open, dim: !open);
    if (next && !reducedMotion) {
      box = AnimatedBuilder(
        animation: pulse,
        child: box,
        builder: (context, child) => Transform.scale(scale: 1 + .045 * Curves.easeInOut.transform(pulse.value), child: child),
      );
    }
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: Padding(padding: const EdgeInsets.all(4), child: box)),
                  if (neat) const Positioned(right: 0, top: 0, child: Icon(Icons.star_rounded, color: TT.star, size: 24, shadows: [Shadow(color: Colors.white, blurRadius: 4)])),
                  if (!open) const Center(child: Icon(Icons.lock_rounded, color: TT.inkSoft, size: 22)),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: next ? style.accent : (tucked ? Colors.white : Colors.transparent),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$n',
                style: TextStyle(fontFamily: display, fontWeight: FontWeight.w600, fontSize: 15, color: next ? Colors.white : (open ? TT.ink : TT.inkSoft)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
