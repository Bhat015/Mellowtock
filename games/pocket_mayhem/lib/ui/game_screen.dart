import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart' hide Simulation;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../game/game.dart';
import '../services/game_store.dart';
import '../services/monetization/monetization_controller.dart';
import '../services/sound_service.dart';
import 'contraption_painter.dart';
import 'theme.dart';
import 'world_style.dart';

class GameScreen extends StatefulWidget {
  final int initialIndex;
  final GameStore store;
  final MonetizationController monetization;
  final bool daily;
  final DailyChallenge? dailyChallenge;
  const GameScreen({
    super.key,
    required this.initialIndex,
    required this.store,
    required this.monetization,
    this.daily = false,
    this.dailyChallenge,
  });
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late int index;
  late List<Placement> placements;
  late String selected;
  late final Ticker _ticker;
  final ValueNotifier<double> _clock = ValueNotifier(0);
  final ScrollController _sceneScroll = ScrollController();
  final List<List<Placement>> _history = [];
  final List<Vec2> _trail = [];
  final SoundService _sound = SoundService();
  Simulation? sim;
  Duration _previous = Duration.zero;
  double _activeSeconds = 0;
  bool _paused = false;
  int _backgroundEpoch = 0;
  bool _hintUsed = false;
  bool _firstCompletion = false;
  bool _navigating = false;
  int _medals = 0;
  int _hintStage = 0;
  bool _craft = false;
  bool _remix = false;
  DailyChallenge? _dailyChallenge;
  int _lastImpact = 0;
  int? _hintSocket;
  Vec2? _dragPosition;
  double? _planningBoardWidth;
  DateTime _lastInteraction = DateTime.now();
  GameLevel get level => _dailyChallenge?.level ?? levels[index];
  bool get running => sim?.status == SimulationStatus.running;
  bool get finished => sim?.finished ?? false;
  bool get won => sim?.status == SimulationStatus.won;
  bool get gentle =>
      widget.store.reducedMotion || MediaQuery.of(context).disableAnimations;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    index = widget.initialIndex;
    _dailyChallenge =
        widget.dailyChallenge ??
        (widget.daily ? widget.store.dailyChallenge : null);
    _load();
    _ticker = createTicker(_tick)..start();
  }

  void _load() {
    placements = widget.daily
        ? List.of(level.initialPlacements)
        : widget.store.draft(level);
    selected = level.gadgets.first.id;
    sim = null;
    _history.clear();
    _trail.clear();
    _hintUsed = false;
    _hintStage = 0;
    _craft = false;
    _remix = false;
    _hintSocket = null;
    _dragPosition = null;
    _lastImpact = 0;
    _medals = 0;
    _firstCompletion = false;
    _navigating = false;
    _planningBoardWidth = null;
    _lastInteraction = DateTime.now();
  }

  void _tick(Duration elapsed) {
    final delta = math.min(.05, (elapsed - _previous).inMicroseconds / 1000000);
    _previous = elapsed;
    if (_paused) return;
    _clock.value = elapsed.inMicroseconds / 1000000;
    if (!finished &&
        DateTime.now().difference(_lastInteraction).inSeconds < 45) {
      _activeSeconds += delta;
      if (_activeSeconds >= 1) {
        widget.monetization.trackActivePlay(
          Duration(milliseconds: (_activeSeconds * 1000).round()),
        );
        _activeSeconds = 0;
      }
    }
    final current = sim;
    if (current == null || current.finished) return;
    current.advance(delta);
    _trail.add(current.ballPosition);
    if (_trail.length > 26) _trail.removeAt(0);
    if (current.impactCount > _lastImpact) {
      _lastImpact = current.impactCount;
      _sound.enabled = widget.store.sound;
      _sound.play('tap');
    }
    if (current.finished) _finish();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _backgroundEpoch++;
    if (state != AppLifecycleState.resumed && !_navigating) {
      _paused = true;
      _sound.stop();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _clock.dispose();
    _sceneScroll.dispose();
    _sound.dispose();
    if (_activeSeconds > 0) {
      widget.monetization.trackActivePlay(
        Duration(milliseconds: (_activeSeconds * 1000).round()),
      );
    }
    super.dispose();
  }

  void _touch() {
    _lastInteraction = DateTime.now();
    _sound.music(widget.store.music);
  }

  void _feedback() {
    _sound.music(widget.store.music);
    if (widget.store.haptics) HapticFeedback.selectionClick();
    _sound.enabled = widget.store.sound;
    _sound.play('click');
  }

  void _edit(List<Placement> next) {
    if (running || finished || _paused) return;
    _touch();
    _history.add(List.of(placements));
    setState(() {
      placements = next;
      _hintSocket = null;
    });
    if (!widget.daily) unawaited(widget.store.saveDraft(level, placements));
    _feedback();
  }

  void _rotate(int direction) {
    final p = placements.firstWhere((p) => p.gadgetId == selected);
    final g = level.gadgets.firstWhere((g) => g.id == selected);
    _edit(
      placements
          .map(
            (item) => item.gadgetId == selected
                ? item.copyWith(
                    rotationIndex:
                        (p.rotationIndex + direction) % g.angles.length,
                  )
                : item,
          )
          .toList(),
    );
  }

  void _moveTo(int socket) {
    final p = placements.firstWhere((p) => p.gadgetId == selected);
    if (p.socketIndex == socket) return;
    _edit(
      placements.map((item) {
        if (item.gadgetId == selected) {
          return item.copyWith(socketIndex: socket);
        }
        if (item.socketIndex == socket) {
          return item.copyWith(socketIndex: p.socketIndex);
        }
        return item;
      }).toList(),
    );
  }

  void _undo() {
    if (_history.isEmpty || sim != null) return;
    setState(() => placements = _history.removeLast());
    if (!widget.daily) unawaited(widget.store.saveDraft(level, placements));
    _feedback();
  }

  void _reset() {
    _touch();
    setState(() {
      sim = null;
      _trail.clear();
      _lastImpact = 0;
      _dragPosition = null;
    });
  }

  void _launch() {
    if (_paused) return;
    _touch();
    _feedback();
    _sound.play('launch');
    setState(() {
      sim = Simulation(level, placements);
      _trail.clear();
      _lastImpact = 0;
      _hintSocket = null;
    });
    _scrollSceneToEnd(false);
  }

  void _finish() {
    if (won) {
      _medals =
          1 +
          (_hintUsed ? 0 : 1) +
          (!_hintUsed && sim!.elapsed <= level.parTime ? 1 : 0);
      _firstCompletion =
          !widget.daily &&
          !widget.store.isCompleted(level.id) &&
          widget.monetization.recordLevelCompletion('${level.id}');
      _craft = level.craftGoal != null && sim!.meets(level.craftGoal!);
      _remix = level.remixGoal != null && sim!.meets(level.remixGoal!);
      if (_dailyChallenge case final challenge?) {
        unawaited(
          widget.store.recordDailyWin(
            challenge,
            sim!.elapsed,
            craft: _craft,
            remix: _remix,
          ),
        );
      } else {
        unawaited(
          widget.store.recordWin(
            level,
            _medals,
            sim!.elapsed,
            daily: widget.daily,
            craft: _craft,
            remix: _remix,
          ),
        );
      }
      _sound.play('win');
      if (widget.store.haptics) HapticFeedback.mediumImpact();
    } else {
      _sound.play('miss');
    }
    setState(() {});
    _scrollSceneToEnd(true);
  }

  Future<void> _next() async {
    if (_navigating) return;
    setState(() => _navigating = true);
    // Exits are never ad opportunities, including the final campaign board.
    if (widget.daily || index + 1 >= levels.length) {
      Navigator.of(context).pop();
      return;
    }
    _sound.stop();
    await widget.monetization.beforeNextLevel(
      firstCompletion: _firstCompletion,
    );
    if (!mounted) return;
    setState(() {
      index++;
      _load();
      _paused =
          WidgetsBinding.instance.lifecycleState != null &&
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;
    });
    _scrollSceneToEnd(false);
  }

  void _hint() {
    _touch();
    if (_hintStage < level.hints.length) {
      setState(() {
        _hintUsed = true;
        _hintStage++;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 7),
          content: Text(level.hints[_hintStage - 1]),
        ),
      );
      return;
    }
    final hint = nextHint(level, placements);
    if (hint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This looks promising. Press play and see what happens.',
          ),
        ),
      );
      return;
    }
    final gadget = level.gadgets.firstWhere((g) => g.id == hint.gadgetId);
    final name = _kind(gadget.kind);
    final degrees = (gadget.angles[hint.rotationIndex] * 180 / math.pi).round();
    setState(() {
      _hintUsed = true;
      selected = hint.gadgetId;
      _hintSocket = hint.socketIndex;
    });
    _touch();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Text(
          'Try the $name at spot ${hint.socketIndex + 1}, turned to $degrees°. One little change at a time.',
        ),
      ),
    );
  }

  Future<void> _goals() async {
    final wasPaused = _paused;
    final backgroundEpoch = _backgroundEpoch;
    _paused = true;
    _sound.stop();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .8,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  level.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  WorldStyle.forIndex(level.worldIndex).name,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 18),
                const Text(
                  'DELIVER',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: MayhemColors.teal,
                  ),
                ),
                Text(
                  level.requiredCheckpointIds.isEmpty
                      ? 'Guide the biscuit into the bowl from above.'
                      : 'Pass through the marked delivery rings, then enter the bowl from above.',
                ),
                if (level.craftGoal case final goal?) ...[
                  const SizedBox(height: 16),
                  Text(
                    'CRAFT · ${goal.title}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: MayhemColors.teal,
                    ),
                  ),
                  Text(goal.description),
                ],
                if (level.remixGoal case final goal?) ...[
                  const SizedBox(height: 16),
                  Text(
                    'REMIX · ${goal.title}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: MayhemColors.coralDark,
                    ),
                  ),
                  Text(goal.description),
                ],
                const Divider(height: 32),
                const Text(
                  'Move a piece to a numbered spot, then rotate it. Dragging and the Spot button do the same thing. Undo any edit, and retry as often as you like.',
                ),
                if (level.switches.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Touch a lettered sensor to activate its matching machinery. A timer ring fills during any delay; shutters then open and linked fans or belts start.',
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'The lightbulb offers small clues first, then an exact placement. Hints are free and never take away a delivery or mastery badge.',
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) {
      setState(
        () => _paused =
            wasPaused ||
            _backgroundEpoch != backgroundEpoch ||
            (WidgetsBinding.instance.lifecycleState != null &&
                WidgetsBinding.instance.lifecycleState !=
                    AppLifecycleState.resumed),
      );
      if (!_paused) _touch();
    }
  }

  String _kind(PartKind kind) => switch (kind) {
    PartKind.ramp => 'ramp',
    PartKind.spring => 'spring',
    PartKind.fan => 'fan',
    PartKind.bumper => 'bounce pad',
    PartKind.belt => 'belt',
    PartKind.gate => 'shutter',
  };
  IconData _icon(PartKind kind) => switch (kind) {
    PartKind.ramp => Icons.trending_down_rounded,
    PartKind.spring => Icons.vertical_align_top_rounded,
    PartKind.fan => Icons.air_rounded,
    PartKind.bumper => Icons.unfold_more_rounded,
    PartKind.belt => Icons.double_arrow_rounded,
    PartKind.gate => Icons.door_sliding_outlined,
  };

  Vec2 _point(Offset local, Size size) => Vec2(
    local.dx / size.width * boardWidth,
    local.dy / size.height * boardHeight,
  );
  String? _hitPart(Vec2 p) {
    String? nearest;
    var distance = 48.0;
    for (final part in level.resolveParts(placements).where((p) => p.movable)) {
      final d = (part.position - p).length;
      if (d < distance) {
        distance = d;
        nearest = part.id;
      }
    }
    return nearest;
  }

  int? _hitSocket(Vec2 p) {
    var distance = 48.0;
    int? nearest;
    for (var i = 0; i < level.sockets.length; i++) {
      final d = (level.sockets[i] - p).length;
      if (d < distance) {
        distance = d;
        nearest = i;
      }
    }
    return nearest;
  }

  Widget _board(Size size) => Listener(
    onPointerCancel: (_) {
      // An accepted pan may end on cancellation; only pointer-up commits a drop.
      if (_dragPosition != null) setState(() => _dragPosition = null);
    },
    child: GestureDetector(
      dragStartBehavior: DragStartBehavior.down,
      onTapUp: sim != null
          ? null
          : (details) {
              _touch();
              final p = _point(details.localPosition, size);
              final hit = _hitPart(p);
              if (hit != null) {
                setState(() => selected = hit);
                _feedback();
              } else if (_hitSocket(p) case final socket?) {
                _moveTo(socket);
              }
            },
      onPanStart: sim != null
          ? null
          : (details) {
              _touch();
              final p = _point(details.localPosition, size);
              final hit = _hitPart(p);
              if (hit != null) {
                setState(() {
                  selected = hit;
                  _dragPosition = p;
                });
              }
            },
      onPanUpdate: sim != null
          ? null
          : (details) {
              if (_dragPosition != null) {
                setState(
                  () => _dragPosition = _point(details.localPosition, size),
                );
              }
            },
      onPanEnd: sim != null
          ? null
          : (details) {
              final p = _dragPosition;
              if (p == null) return;
              final socket = _hitSocket(p);
              setState(() => _dragPosition = null);
              if (socket != null) _moveTo(socket);
            },
      onPanCancel: () => setState(() => _dragPosition = null),
      child: Semantics(
        label:
            'Biscuit contraption. Select a gadget below, use Spot to choose a numbered spot, and the rotate buttons to aim it.',
        image: true,
        child: CustomPaint(
          size: size,
          painter: ContraptionPainter(
            level: level,
            placements: placements,
            clock: _clock,
            trail: _trail,
            simulation: sim,
            selectedId: selected,
            reducedMotion: gentle,
            showSockets: sim == null,
            hintSocket: _hintSocket,
            dragPosition: _dragPosition,
            biscuitColor: widget.store.selectedCosmetic.id == 'classic'
                ? null
                : Color(widget.store.selectedCosmetic.biscuitColor),
            trailColor: Color(widget.store.selectedCosmetic.trailColor),
          ),
        ),
      ),
    ),
  );

  void _scrollSceneToEnd(bool end) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sceneScroll.hasClients) return;
      _sceneScroll.jumpTo(end ? _sceneScroll.position.maxScrollExtent : 0);
    });
  }

  Widget _scene(List<Widget> children) => LayoutBuilder(
    builder: (context, constraints) {
      // Large type and short displays need a readable board plus scrollable
      // controls, rather than compressing the contraption into a tiny gap.
      final scroll =
          MediaQuery.textScalerOf(context).scale(1) > 1.5 ||
          constraints.maxHeight < 580;
      if (!scroll) return Column(children: children);
      return SingleChildScrollView(
        controller: _sceneScroll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final child in children)
              if (child is Expanded)
                SizedBox(
                  height:
                      (constraints.maxWidth - 28) * boardHeight / boardWidth,
                  child: child.child,
                )
              else
                child,
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Stack(
              children: [
                ExcludeSemantics(
                  excluding: _paused,
                  child: _scene([
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Back to workshop',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.daily
                                      ? 'DAILY · ${_dailyChallenge?.dateKey ?? ''}'
                                      : 'LITTLE CONTRAPTION ${index + 1} / ${levels.length}',
                                  style: theme.bodySmall?.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 1.4,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(level.title, style: theme.titleLarge),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Puzzle goals & how to play',
                            onPressed: _goals,
                            icon: const Icon(Icons.info_outline_rounded),
                          ),
                          IconButton(
                            tooltip: 'Pause',
                            onPressed: () {
                              _sound.stop();
                              setState(() => _paused = true);
                            },
                            icon: const Icon(Icons.pause_rounded),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 6, 22, 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(level.subtitle, style: theme.bodySmall),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final availableWidth = math.min(
                              constraints.maxWidth,
                              constraints.maxHeight * boardWidth / boardHeight,
                            );
                            if (sim == null) {
                              _planningBoardWidth = availableWidth;
                            }
                            final width = math.min(
                              availableWidth,
                              _planningBoardWidth ?? availableWidth,
                            );
                            final size = Size(
                              width,
                              width * boardHeight / boardWidth,
                            );
                            return Align(
                              alignment: Alignment.topCenter,
                              child: RepaintBoundary(child: _board(size)),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                      child: gentle
                          ? (finished ? _result(theme) : _controls(theme))
                          : AnimatedSize(
                              duration: const Duration(milliseconds: 240),
                              alignment: Alignment.bottomCenter,
                              child: finished
                                  ? _result(theme)
                                  : _controls(theme),
                            ),
                    ),
                  ]),
                ),
                if (_paused)
                  Positioned.fill(
                    child: ColoredBox(
                      color: MayhemColors.ink.withValues(alpha: .35),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: SoftPanel(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.nightlight_round,
                                  color: MayhemColors.teal,
                                  size: 36,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'A little breather',
                                  style: theme.headlineMedium,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Your contraption can wait.',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: () => setState(() {
                                      _paused = false;
                                      _touch();
                                    }),
                                    child: const Text('Keep tinkering'),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Back to workshop'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _controls(TextTheme theme) {
    if (running) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('A little idea in motion…', style: theme.titleLarge),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Back to tinkering'),
            ),
          ),
        ],
      );
    }
    final p = placements.firstWhere((p) => p.gadgetId == selected);
    final g = level.gadgets.firstWhere((g) => g.id == selected);
    final angle = (g.angles[p.rotationIndex] * 180 / math.pi).round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'YOUR LITTLE CHANGES',
                style: theme.bodySmall?.copyWith(
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Undo last change',
              onPressed: _history.isEmpty ? null : _undo,
              icon: const Icon(Icons.undo_rounded, size: 21),
            ),
            IconButton(
              tooltip: 'One small hint',
              onPressed: _hint,
              icon: const Icon(Icons.lightbulb_outline_rounded, size: 21),
            ),
          ],
        ),
        Row(
          children: [
            for (var i = 0; i < level.gadgets.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  selected: selected == level.gadgets[i].id,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: selected == level.gadgets[i].id
                          ? MayhemColors.mint.withValues(alpha: .45)
                          : null,
                      side: BorderSide(
                        color: selected == level.gadgets[i].id
                            ? MayhemColors.teal
                            : MayhemColors.line,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () =>
                        setState(() => selected = level.gadgets[i].id),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_icon(level.gadgets[i].kind), size: 18),
                        const SizedBox(height: 2),
                        Text(
                          '${_kind(level.gadgets[i].kind)} ${i + 1}',
                          maxLines: 1,
                          softWrap: false,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () =>
                    _moveTo((p.socketIndex + 1) % level.sockets.length),
                icon: const Icon(Icons.open_with_rounded, size: 17),
                label: Text('Spot ${p.socketIndex + 1}'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Rotate left',
              onPressed: () => _rotate(-1),
              icon: const Icon(Icons.rotate_left_rounded),
            ),
            SizedBox(
              width: 52,
              child: Text(
                '$angle°',
                textAlign: TextAlign.center,
                style: theme.bodySmall,
              ),
            ),
            IconButton(
              tooltip: 'Rotate right',
              onPressed: () => _rotate(1),
              icon: const Icon(Icons.rotate_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _launch,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Let it roll'),
          ),
        ),
      ],
    );
  }

  Widget _result(TextTheme theme) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            won ? Icons.check_circle_rounded : Icons.auto_fix_high_rounded,
            color: won ? MayhemColors.teal : MayhemColors.coral,
            size: 23,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              won ? 'Delightfully delivered!' : 'A little adjustment?',
              style: theme.titleLarge,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      if (!won)
        Text(
          sim?.failReason ?? 'Try a different angle.',
          textAlign: TextAlign.center,
          style: theme.bodySmall,
        ),
      if (won) ...[
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            const Text(
              '✓ Delivered',
              style: TextStyle(color: MayhemColors.teal),
            ),
            if (level.craftGoal != null)
              Text(
                '${_craft ? '✓' : '○'} Craft',
                style: TextStyle(
                  color: _craft ? MayhemColors.teal : MayhemColors.muted,
                ),
              ),
            if (level.remixGoal != null)
              Text(
                '${_remix ? '✓' : '○'} Remix',
                style: TextStyle(
                  color: _remix ? MayhemColors.teal : MayhemColors.muted,
                ),
              ),
          ],
        ),
        Text(
          level.craftGoal != null || level.remixGoal != null
              ? 'Another route? Open goals to explore your mastery challenges.'
              : 'A small idea, beautifully delivered.',
          textAlign: TextAlign.center,
          style: theme.bodySmall,
        ),
      ],
      const SizedBox(height: 12),
      Row(
        children: [
          if (won) ...[
            Tooltip(
              message: 'Try another route',
              child: OutlinedButton(
                onPressed: _reset,
                child: const Icon(Icons.replay_rounded),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: _navigating ? null : _next,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(
                  widget.daily || index + 1 >= levels.length
                      ? 'Workshop'
                      : 'Next puzzle',
                ),
              ),
            ),
          ] else
            Expanded(
              child: FilledButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Tweak & try again'),
              ),
            ),
        ],
      ),
    ],
  );
}
