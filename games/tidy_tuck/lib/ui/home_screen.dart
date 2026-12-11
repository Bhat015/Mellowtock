import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/game.dart';
import '../services/app_services.dart';
import '../services/catalog.dart';
import '../services/monetization/monetization_controller.dart';
import '../services/progress.dart';
import 'palette.dart';
import 'puzzle/puzzle_screen.dart';
import 'room_screen.dart';
import 'settings_screen.dart';
import 'theme.dart';
import 'widgets/box_thumb.dart';
import 'widgets/common.dart';
import 'widgets/save_notice.dart';

Route<void> fadeRoute(Widget page) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 280),
  reverseTransitionDuration: const Duration(milliseconds: 220),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, a, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
    child: SlideTransition(
      position: Tween(begin: const Offset(0, .03), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
      child: child,
    ),
  ),
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ambient = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..repeat();
  bool _dailyLoading = false;

  AppServices get s => widget.services;

  @override
  void initState() {
    super.initState();
    s.progress.dailyTopUp(Catalog.todayKey());
    s.monetization.setConsentSurface(ConsentSurface.home);
    // Start generating today's box early so the card opens instantly.
    s.catalog.daily(Catalog.today());
  }

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    // Tuck appears at big moments (hints, finishing): have him ready.
    for (final pose in TuckPose.values) {
      precacheImage(AssetImage('assets/tuck/tuck_${pose.name}.png'), context);
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  Future<void> _open(Widget page) async {
    s.feel.play('tap');
    s.monetization.setConsentSurface(ConsentSurface.hidden);
    await Navigator.of(context).push(fadeRoute(page));
    if (!mounted) return;
    s.progress.dailyTopUp(Catalog.todayKey());
    s.monetization.setConsentSurface(ConsentSurface.home);
    setState(() {});
  }

  Future<void> _playDaily() async {
    if (_dailyLoading) return;
    setState(() => _dailyLoading = true);
    final key = Catalog.todayKey();
    try {
      final level = await s.catalog.daily(Catalog.today());
      if (!mounted) return;
      setState(() => _dailyLoading = false);
      await _open(PuzzleScreen(services: s, level: level, dayKey: key));
    } on Object {
      if (mounted) {
        setState(() => _dailyLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Today's box isn't ready. Please try again.")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomPaint(
        painter: _Wallpaper(),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: s.progress,
            builder: (context, _) => CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _header(context)),
                SliverToBoxAdapter(child: SaveNotice(progress: s.progress)),
                SliverToBoxAdapter(child: _continueCard(context)),
                SliverToBoxAdapter(child: _dailyCard(context)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
                    child: Row(
                      children: [
                        Expanded(child: Text('Rooms', style: Theme.of(context).textTheme.headlineSmall)),
                        Icon(Icons.star_rounded, color: TT.star, size: 20),
                        const SizedBox(width: 4),
                        Text('${s.progress.totalNeat}', style: Theme.of(context).textTheme.labelLarge),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            '${s.progress.totalTucked}/${rooms.length * boxesPerRoom} tucked',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: TT.inkSoft),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList.builder(itemCount: rooms.length, itemBuilder: (context, i) => _roomCard(context, i)),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 14, 6),
      child: Row(
        children: [
          const Expanded(child: Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, child: _Wordmark()))),
          const SizedBox(width: 8),
          Semantics(
            container: true,
            label: '${s.progress.hints} hints',
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: const Color(0xFFFFF3CF), borderRadius: BorderRadius.circular(20), border: Border.all(color: TT.line)),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_rounded, size: 20, color: Color(0xFFE0A21B)),
                  const SizedBox(width: 4),
                  Text('${s.progress.hints}', style: const TextStyle(fontFamily: display, fontWeight: FontWeight.w600, fontSize: 17, color: TT.ink)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          RoundButton(icon: Icons.settings_rounded, label: 'Settings', onTap: () => _open(SettingsScreen(services: s))),
        ],
      ),
    );
  }

  Widget _continueCard(BuildContext context) {
    final id = s.progress.nextBoxId();
    final level = id == null ? null : s.catalog.byId(id);
    final theme = Theme.of(context).textTheme;
    if (level == null) {
      return _Card(
        color: const Color(0xFFFFF6E0),
        child: Row(
          children: [
            const TuckView(pose: TuckPose.cheer, size: 96),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Everything is tidy!', style: theme.headlineSmall),
                  const SizedBox(height: 6),
                  Text('You tucked every box in the house. Come back for the Daily Tuck, or chase the Neat stars.', style: theme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final style = styleForRoom(level.room);
    final started = s.progress.draft(level.id) != null;
    final fresh = s.progress.totalTucked == 0 && !started;
    return _Card(
      color: style.background,
      border: style.frame.withValues(alpha: .5),
      onTap: () => _open(PuzzleScreen(services: s, level: level)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 168),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(rooms[level.room].name.toUpperCase(), style: theme.labelMedium?.copyWith(color: style.accent, letterSpacing: 1.3)),
                  const SizedBox(height: 4),
                  Text(fresh ? 'Your first box' : 'Box ${level.number}', style: theme.headlineMedium),
                  const SizedBox(height: 14),
                  PillButton(
                    label: fresh ? 'Start tidying' : (started ? 'Continue' : 'Play'),
                    icon: Icons.play_arrow_rounded,
                    color: TT.sageDeep,
                    textColor: Colors.white,
                    onTap: () => _open(PuzzleScreen(services: s, level: level)),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 132,
              height: 150,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(top: 34, child: BoxThumb(level: level)),
                  Positioned(
                    right: 6,
                    top: -6,
                    child: TuckView(pose: TuckPose.peek, size: 72, bob: _ambient, reducedMotion: s.progress.reducedMotion),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dailyCard(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final key = Catalog.todayKey();
    final done = s.progress.dailyDone(key);
    final streak = s.progress.dailyStreak(key);
    final now = DateTime.now();
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return _Card(
      color: TT.card,
      onTap: _playDaily,
      child: Row(
        children: [
          Container(
            width: 62,
            height: 66,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: TT.line, width: 1.5)),
            child: Column(
              children: [
                Container(
                  height: 20,
                  decoration: const BoxDecoration(color: TT.coral, borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
                  alignment: Alignment.center,
                  child: Text(days[now.weekday - 1].toUpperCase(), style: const TextStyle(fontFamily: body, fontWeight: FontWeight.w800, fontSize: 11, color: Colors.white, letterSpacing: 1)),
                ),
                Expanded(
                  child: Center(child: Text('${now.day}', style: const TextStyle(fontFamily: display, fontWeight: FontWeight.w600, fontSize: 26, color: TT.ink))),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Tuck', style: theme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  done
                      ? (streak > 1 ? 'Done today · $streak-day streak' : 'Done today · see you tomorrow')
                      : (streak > 0 ? 'A new box for ${now.day} ${months[now.month - 1]} · $streak-day streak' : 'A new box every day'),
                  style: theme.bodyMedium?.copyWith(color: TT.inkSoft),
                ),
              ],
            ),
          ),
          if (_dailyLoading)
            const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: TT.sageDeep))
          else if (done)
            const Icon(Icons.check_circle_rounded, color: TT.sageDeep, size: 32)
          else
            const Icon(Icons.play_circle_fill_rounded, color: TT.coral, size: 36),
        ],
      ),
    );
  }

  Widget _roomCard(BuildContext context, int i) {
    final room = rooms[i];
    final style = roomStyles[i];
    final open = s.progress.roomUnlocked(i);
    final count = s.progress.tuckedInRoom(i);
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Semantics(
        container: true,
        button: open,
        label: open ? '${room.name}, $count of $boxesPerRoom tucked' : '${room.name}, locked',
        excludeSemantics: true,
        child: Material(
          color: open ? style.background : const Color(0xFFF1ECE2),
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: open
                ? () => _open(RoomScreen(services: s, room: i))
                : () {
                    s.feel.play('nope');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Tuck $unlockThreshold boxes in the ${rooms[i - 1].name} to open this room.')),
                    );
                  },
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: open ? style.frame.withValues(alpha: .45) : TT.line, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: open ? style.felt : const Color(0xFFE4DED2),
                      shape: BoxShape.circle,
                      border: Border.all(color: open ? style.frame : TT.line, width: 4),
                    ),
                    alignment: Alignment.center,
                    child: open
                        ? _FitSprite(style.icon, 44)
                        : Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              Opacity(
                                opacity: .35,
                                child: ColorFiltered(
                                  colorFilter: const ColorFilter.mode(Color(0xFFB9AE9C), BlendMode.srcATop),
                                  child: _FitSprite(style.icon, 40),
                                ),
                              ),
                              const Positioned(right: -6, bottom: -6, child: _LockBadge()),
                            ],
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(room.name, style: theme.titleLarge?.copyWith(color: open ? TT.ink : TT.inkSoft))),
                            if (open) Text('$count/$boxesPerRoom', style: theme.labelLarge?.copyWith(color: style.accent)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          open ? room.blurb : 'Tuck $unlockThreshold boxes in the ${rooms[math.max(0, i - 1)].name} to open.',
                          style: theme.bodySmall?.copyWith(color: TT.inkSoft),
                        ),
                        if (open) ...[
                          const SizedBox(height: 8),
                          _ShelfDots(room: i, services: s, style: style),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An item sprite scaled to fit a square, whatever its footprint.
class _FitSprite extends StatelessWidget {
  const _FitSprite(this.kind, this.size);
  final String kind;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: FittedBox(child: Image.asset('assets/items/$kind.png', filterQuality: FilterQuality.medium, excludeFromSemantics: true)),
  );
}

class _LockBadge extends StatelessWidget {
  const _LockBadge();
  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    decoration: BoxDecoration(color: TT.inkSoft, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
    child: const Icon(Icons.lock_rounded, color: Colors.white, size: 14),
  );
}

class _ShelfDots extends StatelessWidget {
  const _ShelfDots({required this.room, required this.services, required this.style});
  final int room;
  final AppServices services;
  final RoomStyle style;
  @override
  Widget build(BuildContext context) {
    final p = services.progress;
    return Row(
      children: [
        for (var n = 1; n <= boxesPerRoom; n++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.2),
              child: AspectRatio(
                aspectRatio: .9,
                child: () {
                  final id = Progress.boxId(room, n);
                  final tucked = p.isTucked(id);
                  final neat = p.isNeat(id);
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: tucked ? (neat ? TT.star : style.frame) : Colors.white.withValues(alpha: .7),
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: tucked ? Color.lerp(style.frame, Colors.black, .25)! : style.frame.withValues(alpha: .35), width: 1),
                    ),
                  );
                }(),
              ),
            ),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, required this.color, this.onTap, this.border});
  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final Color? border;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: border ?? TT.line, width: 1.5),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 14, offset: const Offset(0, 5))],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();
  @override
  Widget build(BuildContext context) {
    const colors = [TT.coral, Color(0xFFE59A3B), TT.sageDeep, TT.sky];
    const word = 'Tidy Tuck';
    var k = 0;
    return Semantics(
      container: true,
      header: true,
      label: 'Tidy Tuck',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final ch in word.characters)
            if (ch == ' ')
              const SizedBox(width: 8)
            else
              Transform.rotate(
                angle: ((k++ % 3) - 1) * .05,
                child: Text(
                  ch,
                  style: TextStyle(
                    fontFamily: display,
                    fontWeight: FontWeight.w700,
                    fontSize: 32,
                    height: 1,
                    color: colors[(k - 1) % colors.length],
                    shadows: const [Shadow(color: Colors.white, offset: Offset(0, 2))],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// Soft wallpaper: tiny scattered dots on warm paper.
class _Wallpaper extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = TT.paper);
    final dot = Paint()..color = const Color(0xFFEFE2C8);
    const step = 28.0;
    for (var y = 0.0; y < size.height; y += step) {
      final odd = ((y / step).round()).isOdd;
      for (var x = odd ? step / 2 : 0.0; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 2.2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_Wallpaper old) => false;
}
