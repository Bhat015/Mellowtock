import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../game/game.dart';
import '../../services/app_services.dart';
import '../../services/game_feel.dart';
import '../palette.dart';
import '../widgets/common.dart';
import '../widgets/save_notice.dart';
import 'finish.dart';
import 'geometry.dart';
import 'painters.dart';
import 'piece_view.dart';
import 'puzzle_controller.dart';
import 'teach.dart';

/// Playing one box.
class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({super.key, required this.services, required this.level, this.dayKey});

  final AppServices services;
  final Level level;

  /// Set when this is the Daily Tuck.
  final String? dayKey;

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _Drag {
  _Drag(this.id, this.pos, this.grab, {required this.fromBox, required this.lift});
  final String id;
  Offset pos;
  final Offset grab;
  final bool fromBox;
  final double lift;
}

class _PuzzleScreenState extends State<PuzzleScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  late final PuzzleController ctl;
  late final AnimationController _ambient = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
  late final AnimationController _finish = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100));
  final _areaKey = GlobalKey();
  _Drag? _drag;
  BoxGeometry? _geom;
  double? _trayCell;
  Size? _trayFor;
  final Map<String, Rect> _shown = {};
  bool _finishing = false;
  Timer? _noteTimer;
  Timer? _playTimer;
  DateTime _lastTouch = DateTime.now();
  String? _coachPiece;
  bool _coachTurnShown = false;
  bool _foreground = true;

  AppServices get s => widget.services;
  Level get level => widget.level;
  RoomStyle get style => styleForRoom(level.room);
  bool get rm => s.progress.reducedMotion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final draft = s.progress.draft(level.id);
    ctl = PuzzleController(level: level, progress: s.progress, feel: s.feel, dayKey: widget.dayKey, draft: draft);
    ctl.addListener(_onChange);
    s.progress.setLastLevel(level.id);
    if (level.id == 'kitchen-01' && !ctl.startedBefore && !s.progress.isTucked(level.id)) {
      _coachPiece = _pickCoachPiece();
    }
    _playTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_foreground && !ctl.finished && DateTime.now().difference(_lastTouch) < const Duration(seconds: 45)) {
        s.monetization.trackActivePlay(const Duration(seconds: 1));
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeTeach());
    if (ctl.board.complete) {
      // A restored draft that was already complete: finish immediately.
      WidgetsBinding.instance.addPostFrameCallback((_) => _startFinish());
    }
  }

  String? _pickCoachPiece() {
    for (final p in level.solution) {
      final kind = level.piece(p.pieceId).kind;
      final o = orientationsOf(kind);
      if (o[ctl.board.rotationOf(p.pieceId)].key == o[p.rot].key) return p.pieceId;
    }
    return null;
  }

  Future<void> _maybeTeach() async {
    final key = level.teach;
    if (key == null || !mounted) return;
    if (s.progress.teachSeen(key)) return;
    s.progress.markTeachSeen(key);
    await showTeachCard(context, key: key, room: rooms[level.room], reducedMotion: rm);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
  }

  void _onChange() {
    if (!mounted) return;
    if (ctl.finished && !_finishing) _startFinish();
    final note = ctl.note;
    if (note != null) {
      _noteTimer?.cancel();
      final v = ctl.noteVersion;
      _noteTimer = Timer(const Duration(milliseconds: 3600), () {
        if (mounted && ctl.noteVersion == v) ctl.clearNote();
      });
    }
    if (_coachPiece != null && ctl.moves > 0) _coachPiece = null;
    if (level.id == 'kitchen-01' && !_coachTurnShown && ctl.moves == 1 && ctl.turnsMade == 0 && !ctl.finished) {
      _coachTurnShown = true;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && ctl.turnsMade == 0 && !ctl.finished) ctl.say('Tip: tap a thing to turn it.');
      });
    }
    setState(() {});
  }

  Future<void> _startFinish() async {
    if (_finishing) return;
    _finishing = true;
    _drag = null;
    if (widget.dayKey == null) s.monetization.recordLevelCompletion(level.id);
    s.feel.play('chime');
    if (!rm) {
      final order = [...ctl.board.placed.values]..sort((a, b) => (a.y * 20 + a.x).compareTo(b.y * 20 + b.x));
      for (final p in order) {
        if (!mounted) return;
        setState(() => _bump(p.pieceId));
        await Future<void>.delayed(const Duration(milliseconds: 55));
      }
      await Future<void>.delayed(const Duration(milliseconds: 160));
    }
    if (!mounted) return;
    _finish.forward(from: 0);
    Future.delayed(Duration(milliseconds: rm ? 150 : 560), () {
      if (!mounted) return;
      s.feel.play('lid');
      s.feel.haptic(HapticKind.finish);
    });
    if (ctl.result?.newNeat ?? false) {
      Future.delayed(Duration(milliseconds: rm ? 300 : 1150), () {
        if (mounted) s.feel.play('star');
      });
    }
  }

  final Map<String, int> _extraPulse = {};
  void _bump(String id) => _extraPulse[id] = (_extraPulse[id] ?? 0) + 1;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _noteTimer?.cancel();
    _playTimer?.cancel();
    ctl.removeListener(_onChange);
    ctl.dispose();
    _ambient.dispose();
    _finish.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ input

  Offset _local(Offset global) {
    final box = _areaKey.currentContext?.findRenderObject() as RenderBox?;
    return box?.globalToLocal(global) ?? global;
  }

  void _touch() => _lastTouch = DateTime.now();

  void _panStart(String id, DragStartDetails d) {
    if (ctl.finished || _drag != null) return;
    _touch();
    final local = _local(d.globalPosition);
    final rect = _shown[id];
    var grab = const Offset(.5, .5);
    if (rect != null && rect.width > 0 && rect.height > 0) {
      grab = Offset(((local.dx - rect.left) / rect.width).clamp(0.0, 1.0), ((local.dy - rect.top) / rect.height).clamp(0.0, 1.0));
    }
    final touch = d.kind == null || d.kind == PointerDeviceKind.touch || d.kind == PointerDeviceKind.stylus;
    final cell = _geom?.cell ?? 40;
    ctl.clearNote();
    if (ctl.selected != null) ctl.select(null);
    setState(() => _drag = _Drag(id, local, grab, fromBox: ctl.board.isPlaced(id), lift: touch ? cell * .9 : 0));
    s.feel.play('pick');
    s.feel.haptic(HapticKind.pick);
  }

  void _panUpdate(String id, DragUpdateDetails d) {
    final drag = _drag;
    if (drag == null || drag.id != id) return;
    setState(() => drag.pos = _local(d.globalPosition));
  }

  void _panEnd(String id) {
    final drag = _drag;
    final g = _geom;
    if (drag == null || drag.id != id || g == null) return;
    _touch();
    final target = _dropTarget(drag, g);
    setState(() => _drag = null);
    if (target != null) {
      ctl.place(id, target.$1, target.$2);
      return;
    }
    final center = _dragCenter(drag, g);
    final overBox = g.outer.inflate(g.cell * .2).contains(center);
    if (drag.fromBox && !overBox) {
      ctl.returnToTray(id);
    } else {
      s.feel.play(overBox ? 'nope' : 'back');
      if (overBox) s.feel.haptic(HapticKind.nope);
    }
  }

  void _panCancel(String id) {
    if (_drag?.id == id) setState(() => _drag = null);
  }

  void _tapPiece(String id) {
    if (ctl.finished) return;
    _touch();
    ctl.clearNote();
    if (s.progress.tapToPlace) {
      if (ctl.selected == id) {
        ctl.turn(id);
      } else {
        ctl.select(id);
      }
      return;
    }
    ctl.turn(id);
  }

  void _tapBoard(Offset local) {
    final g = _geom;
    final id = ctl.selected;
    if (g == null || id == null || ctl.finished) return;
    _touch();
    final p = g.toGrid(local);
    final gx = p.dx.floor(), gy = p.dy.floor();
    final shape = orientationsOf(level.piece(id).kind)[ctl.board.rotationOf(id)];
    for (final c in shape.cells) {
      if (ctl.board.fits(id, gx - c.x, gy - c.y)) {
        ctl.place(id, gx - c.x, gy - c.y);
        return;
      }
    }
    s.feel.play('nope');
    ctl.say("It won't fit there. Try turning it.");
  }

  void _tapTray() {
    final id = ctl.selected;
    if (id != null && ctl.board.isPlaced(id)) {
      ctl.returnToTray(id);
      ctl.select(null);
    }
  }

  Future<void> _hint() async {
    _touch();
    final outcome = await ctl.requestHint();
    if (!mounted) return;
    switch (outcome) {
      case HintOutcome.noTokens:
        await showOutOfHints(context, s);
      case HintOutcome.none:
        ctl.say('Hmm, try tipping a few things out first.');
      case HintOutcome.shown:
      case HintOutcome.busy:
        break;
    }
  }

  // ------------------------------------------------------------------ geometry

  Offset _dragCenter(_Drag d, BoxGeometry g) {
    final kind = level.piece(d.id).kind;
    final o = orientationsOf(kind)[ctl.board.rotationOf(d.id)];
    final w = o.width * g.cell * 1.06, h = o.height * g.cell * 1.06;
    return d.pos - Offset(0, d.lift) + Offset((.5 - d.grab.dx) * w, (.5 - d.grab.dy) * h);
  }

  (int, int)? _dropTarget(_Drag d, BoxGeometry g) {
    final kind = level.piece(d.id).kind;
    final o = orientationsOf(kind)[ctl.board.rotationOf(d.id)];
    final c = _dragCenter(d, g);
    final topLeft = c - Offset(o.width * g.cell / 2, o.height * g.cell / 2);
    return snapAnchor(ctl.board, d.id, g.toGrid(topLeft));
  }

  // ------------------------------------------------------------------ build

  Future<void> _showSaveStatus() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Save progress'),
      scrollable: true,
      content: ListenableBuilder(
        listenable: s.progress,
        builder: (context, _) => s.progress.saveFailed
            ? SaveNotice(progress: s.progress)
            : const Text('Progress saved on this device.'),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to puzzle'))],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final title = widget.dayKey != null ? 'Daily Tuck' : rooms[level.room].name;
    final subtitle = widget.dayKey != null ? _prettyDate(widget.dayKey!) : 'Box ${level.number} of $boxesPerRoom';
    return PopScope(
      canPop: _drag == null,
      child: Scaffold(
        backgroundColor: style.background,
        body: SafeArea(
          child: Column(
            children: [
              // Hints can also change outside this box (rewards, purchases).
              ListenableBuilder(
                listenable: s.progress,
                builder: (context, _) => _TopBar(
                  title: title,
                  subtitle: subtitle,
                  hints: s.progress.hints,
                  busy: ctl.hintBusy,
                  onBack: () => Navigator.of(context).maybePop(),
                  onHint: ctl.finished ? null : _hint,
                  onSaveError: s.progress.saveFailed ? _showSaveStatus : null,
                ),
              ),
              Expanded(child: LayoutBuilder(builder: (context, c) => _playArea(c.biggest))),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: ctl.finished ? 0 : 1,
                child: _BottomBar(
                  canUndo: ctl.canUndo,
                  canTip: ctl.anyPlaced && !ctl.finished,
                  selected: s.progress.tapToPlace ? ctl.selected : null,
                  onUndo: () {
                    _touch();
                    ctl.undo();
                  },
                  onTip: () => _confirmTip(),
                  onTurn: () {
                    final id = ctl.selected;
                    if (id != null) ctl.turn(id);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmTip() async {
    _touch();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tip everything out?'),
        content: const Text('All the things go back to the tray. You can undo this.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep them')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Tip out')),
        ],
      ),
    );
    if (ok == true) ctl.tipOut();
  }

  Widget _playArea(Size area) {
    final w = area.width, h = area.height;
    final lv = level;
    var cell = math.min((w - 36) / (lv.width + .6), (h * .57 - 40) / (lv.height + .6));
    cell = cell.clamp(20.0, 92.0);
    final frame = cell * .3;
    final top = math.max(34.0, cell * .95) + frame;
    final origin = Offset((w - lv.width * cell) / 2, top);
    final g = BoxGeometry(lv, cell, origin);
    _geom = g;
    final trayZone = Rect.fromLTRB(12, g.outer.bottom + 18, w - 12, h - 6);
    final trayInner = trayZone.deflate(14);

    // Tray items: everything not in the box, plus the one being dragged from the tray.
    final drag = _drag;
    final trayItems = <TrayItem>[
      for (final p in lv.pieces)
        if (!ctl.board.isPlaced(p.id))
          () {
            final o = orientationsOf(p.kind)[ctl.board.rotationOf(p.id)];
            return TrayItem(p.id, o.width, o.height);
          }(),
    ];
    if (_trayFor != area) {
      _trayFor = area;
      final all = [
        for (final p in lv.pieces)
          () {
            final o = orientationsOf(p.kind)[p.upright ? 0 : p.startRot % 4];
            return TrayItem(p.id, o.width, o.height);
          }(),
      ];
      _trayCell = fitTrayCell(all, trayInner, cell * .8);
    }
    var trayCell = _trayCell!;
    var layout = flowTray(trayItems, trayCell, trayInner);
    if (layout.height > trayInner.height + .5) {
      trayCell = _trayCell = fitTrayCell(trayItems, trayInner, trayCell);
      layout = flowTray(trayItems, trayCell, trayInner);
    }
    // The mat hugs its starting contents and sits centred in the space left.
    final startHeight = flowTray([
      for (final p in lv.pieces)
        () {
          final o = orientationsOf(p.kind)[p.upright ? 0 : p.startRot % 4];
          return TrayItem(p.id, o.width, o.height);
        }(),
    ], trayCell, trayInner).height;
    final matH = math.min(trayZone.height, math.max(startHeight + 28 + trayCell, trayZone.height * .62));
    final trayRect = Rect.fromCenter(center: trayZone.center, width: trayZone.width, height: matH);
    if (trayRect.height < trayZone.height - 1) {
      layout = flowTray(trayItems, trayCell, trayRect.deflate(14));
    }

    final children = <Widget>[];
    // Background taps (tap-to-place).
    children.add(
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapUp: (d) {
            if (g.outer.contains(d.localPosition)) {
              _tapBoard(d.localPosition);
            } else if (trayRect.contains(d.localPosition)) {
              _tapTray();
            } else if (ctl.selected != null) {
              ctl.select(null);
            }
          },
        ),
      ),
    );
    children.add(Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: TrayMatPainter(trayRect, style)))));
    children.add(Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: TuckBoxPainter(g, style)))));

    // The box itself, for screen readers (and exact geometry in device tests).
    final empty = [
      for (var y = 0; y < lv.height; y++)
        for (var x = 0; x < lv.width; x++)
          if (lv.isOpen(x, y) && ctl.board.occupant(x, y) == null) 1,
    ].length;
    children.add(
      Positioned.fromRect(
        rect: g.grid,
        child: IgnorePointer(
          child: Semantics(
            container: true,
            label: 'The box, ${lv.width} by ${lv.height} squares, $empty empty',
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );

    // Tuck peeks over the box.
    final tuckSize = (cell * 1.9).clamp(58.0, 118.0);
    final anchor = g.tuckAnchor();
    final pose = ctl.hint != null || ctl.hintBusy ? TuckPose.point : TuckPose.peek;
    children.add(
      Positioned(
        left: (anchor.dx - tuckSize * .5).clamp(4.0, w - tuckSize - 4),
        top: anchor.dy - tuckSize * .80,
        width: tuckSize,
        height: tuckSize,
        child: IgnorePointer(
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: ctl.finished ? 0 : 1,
            child: TuckView(pose: pose, size: tuckSize, bob: _ambient, reducedMotion: rm),
          ),
        ),
      ),
    );

    // Hint ghost (tap it to place the item there).
    final hint = ctl.hint;
    if (hint != null) {
      final kind = level.piece(hint.target.pieceId).kind;
      final cells = hint.target.cellsFor(kind);
      children.add(
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _ambient,
              builder: (context, _) => CustomPaint(
                painter: GhostPainter(
                  geometry: g,
                  cells: cells,
                  ok: true,
                  hint: true,
                  pulse: rm ? .5 : (.5 + .5 * math.sin(_ambient.value * math.pi * 4)),
                ),
              ),
            ),
          ),
        ),
      );
      final r = g.placementRect(kind, hint.target.x, hint.target.y, hint.target.rot);
      children.add(
        Positioned.fromRect(
          rect: r,
          child: Semantics(
            container: true,
            button: true,
            label: 'Put the ${itemById[kind]!.name.toLowerCase()} here',
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: ctl.acceptHint),
          ),
        ),
      );
    }

    // Drop preview.
    if (drag != null) {
      final target = _dropTarget(drag, g);
      final kind = level.piece(drag.id).kind;
      final rot = ctl.board.rotationOf(drag.id);
      List<Cell> cells = const [];
      var ok = false;
      if (target != null) {
        cells = Placement(drag.id, target.$1, target.$2, rot).cellsFor(kind);
        ok = true;
      } else {
        final c = _dragCenter(drag, g);
        if (g.outer.contains(c)) {
          final o = orientationsOf(kind)[rot];
          final tl = g.toGrid(c - Offset(o.width * g.cell / 2, o.height * g.cell / 2));
          cells = Placement(drag.id, tl.dx.round(), tl.dy.round(), rot).cellsFor(kind);
        }
      }
      children.add(Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: GhostPainter(geometry: g, cells: cells, ok: ok)))));
    }

    // Fixed (glued) items.
    for (final f in level.fixed) {
      final r = g.placementRect(f.kind, f.x, f.y, f.rot);
      children.add(
        PieceView(
          key: ValueKey('fixed-${f.kind}-${f.x}-${f.y}'),
          kind: f.kind,
          center: r.center,
          cell: cell,
          turns: f.rot,
          pinned: true,
          reducedMotion: rm,
          semanticLabel: '${itemById[f.kind]!.name}, glued in place',
        ),
      );
    }

    // Pair threads and hearts.
    if (ctl.board.pairs.isNotEmpty) {
      final alert = ctl.note?.pieces.isNotEmpty == true && ctl.board.allPlaced;
      children.add(
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _ambient,
              builder: (context, _) => CustomPaint(
                painter: PairPainter(
                  geometry: g,
                  board: ctl.board,
                  alert: alert ? (.5 + .5 * math.sin(_ambient.value * math.pi * 6)) : 0,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Items: placed first, then tray, then the one in hand.
    final pairColorOf = <String, Color>{};
    var pi = 0;
    for (final (a, b) in ctl.board.pairs) {
      final color = pairColors[pi++ % pairColors.length];
      pairColorOf[a] = color;
      pairColorOf[b] = color;
    }
    int rank(PieceDef p) => p.id == drag?.id ? 2 : (ctl.board.isPlaced(p.id) ? 0 : 1);
    final ordered = [
      for (final r in const [0, 1, 2])
        for (final p in lv.pieces)
          if (rank(p) == r) p,
    ];
    _shown.clear();
    for (final p in ordered) {
      final rot = ctl.board.rotationOf(p.id);
      final o = orientationsOf(p.kind)[rot];
      final placed = ctl.board.placementOf(p.id);
      final dragging = drag?.id == p.id;
      late Offset center;
      late double pc;
      if (dragging) {
        pc = cell * 1.06;
        center = _dragCenter(drag!, g);
      } else if (placed != null) {
        pc = cell;
        center = g.placementRect(p.kind, placed.x, placed.y, placed.rot).center;
      } else {
        pc = trayCell;
        center = layout.rects[p.id]?.center ?? trayRect.center;
      }
      _shown[p.id] = Rect.fromCenter(center: center, width: o.width * pc, height: o.height * pc);
      final isHint = hint?.target.pieceId == p.id;
      final noted = ctl.note?.pieces.contains(p.id) ?? false;
      final pulse = ctl.pulseOf(p.id) + (_extraPulse[p.id] ?? 0);
      final name = p.item.name;
      final view = PieceView(
        key: ValueKey(p.id),
        kind: p.kind,
        center: center,
        cell: pc,
        turns: ctl.visualTurns(p.id),
        zone: p.zone,
        dragging: dragging,
        reducedMotion: rm,
        glow: (isHint && placed == null) || noted ? 1 : 0,
        glowPulse: rm ? null : _ambient,
        selected: ctl.selected == p.id,
        pairColor: pairColorOf[p.id],
        hitMargin: placed == null ? math.min(12.0, trayCell * .35) : 0,
        pulse: pulse,
        wiggle: ctl.wiggleOf(p.id),
        semanticLabel: '$name, ${placed == null ? 'in the tray' : 'in the box'}${p.upright ? ', this way up' : ''}',
        onTap: ctl.finished ? null : () => _tapPiece(p.id),
        onPanStart: ctl.finished ? null : (d) => _panStart(p.id, d),
        onPanUpdate: (d) => _panUpdate(p.id, d),
        onPanEnd: (_) => _panEnd(p.id),
        onPanCancel: () => _panCancel(p.id),
      );
      children.add(view);
    }

    // First-box coach: a ghost item shows the drag.
    final coach = _coachPiece;
    if (coach != null && drag == null && !ctl.finished) {
      final sol = level.solution.firstWhere((p) => p.pieceId == coach);
      final kind = level.piece(coach).kind;
      final from = _shown[coach];
      final to = g.placementRect(kind, sol.x, sol.y, sol.rot);
      if (from != null) {
        children.add(
          Positioned.fill(
            child: IgnorePointer(
              child: _Coach(animation: rm ? const AlwaysStoppedAnimation(.68) : _ambient,
                  kind: kind, turns: ctl.visualTurns(coach), from: from, to: to, fromCell: trayCell, toCell: cell),
            ),
          ),
        );
      }
    }

    // Tuck's notes.
    final note = ctl.note;
    children.add(
      Positioned(
        right: (w - anchor.dx - tuckSize * .1).clamp(8.0, w * .45),
        top: math.max(2.0, anchor.dy - tuckSize * .8 - 4),
        child: IgnorePointer(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: note == null
                ? const SizedBox.shrink()
                : ConstrainedBox(
                    key: ValueKey(ctl.noteVersion),
                    constraints: BoxConstraints(maxWidth: math.min(250, w * .62)),
                    child: SpeechBubble(text: note.text),
                  ),
          ),
        ),
      ),
    );

    // Finish: lid, stamp and the result panel.
    if (_finishing) {
      children.add(
        Positioned.fill(
          child: FinishLayer(
            animation: _finish,
            geometry: g,
            style: style,
            reducedMotion: rm,
            result: ctl.result,
            panelArea: Rect.fromLTRB(0, g.outer.bottom + 10, w, h),
            title: widget.dayKey != null ? 'Daily Tuck done!' : 'Box ${level.number} tucked!',
            level: level,
            dayKey: widget.dayKey,
            services: s,
          ),
        ),
      );
    }

    return Stack(key: _areaKey, clipBehavior: Clip.none, children: children);
  }

  static String _prettyDate(String key) {
    final d = DateTime.parse(key);
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${d.day} ${months[d.month - 1]}';
  }
}

class _Coach extends StatelessWidget {
  const _Coach({
    required this.animation,
    required this.kind,
    required this.turns,
    required this.from,
    required this.to,
    required this.fromCell,
    required this.toCell,
  });
  final Animation<double> animation;
  final String kind;
  final int turns;
  final Rect from;
  final Rect to;
  final double fromCell;
  final double toCell;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final move = Curves.easeInOutCubic.transform(((t - .18) / .5).clamp(0.0, 1.0));
        final fade = t < .1 ? t / .1 : (t > .82 ? (1 - (t - .82) / .18) : 1.0);
        final center = Offset.lerp(from.center, to.center, move)! + Offset(0, -math.sin(move * math.pi) * toCell * .8);
        final cell = fromCell + (toCell - fromCell) * move;
        final shape = orientationsOf(kind)[0];
        final pressed = t > .12 && t < .72;
        return Stack(
          children: [
            Positioned(
              left: center.dx - shape.width * cell / 2,
              top: center.dy - shape.height * cell / 2,
              child: Opacity(
                opacity: .55 * fade,
                child: Transform.rotate(angle: turns * math.pi / 2, child: PieceArt(kind: kind, cell: cell, lifted: pressed)),
              ),
            ),
            Positioned(
              left: center.dx - 22,
              top: center.dy - 22 + cell * .2,
              child: Opacity(
                opacity: fade,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: pressed ? .55 : .3),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 8)],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.subtitle,
    required this.hints,
    required this.busy,
    required this.onBack,
    required this.onHint,
    required this.onSaveError,
  });
  final String title;
  final String subtitle;
  final int hints;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback? onHint;
  final VoidCallback? onSaveError;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: onBack),
          Expanded(
            child: Column(
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(subtitle, maxLines: 1, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: TT.inkSoft, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (onSaveError != null)
            Semantics(
              liveRegion: true,
              child: RoundButton(
                icon: Icons.warning_amber_rounded,
                label: 'Progress not saved. Open save options',
                color: TT.butter,
                onTap: onSaveError,
              ),
            ),
          RoundButton(
            icon: Icons.lightbulb_rounded,
            label: 'Hint, $hints left',
            color: const Color(0xFFFFF3CF),
            onTap: busy ? null : onHint,
            badge: CountBadge(hints, color: hints > 0 ? TT.coral : TT.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.canUndo,
    required this.canTip,
    required this.selected,
    required this.onUndo,
    required this.onTip,
    required this.onTurn,
  });
  final bool canUndo;
  final bool canTip;
  final String? selected;
  final VoidCallback onUndo;
  final VoidCallback onTip;
  final VoidCallback onTurn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: Row(
        children: [
          Expanded(child: PillButton(label: 'Undo', icon: Icons.undo_rounded, onTap: canUndo ? onUndo : null, expand: true)),
          const SizedBox(width: 10),
          if (selected != null) ...[
            Expanded(child: PillButton(label: 'Turn', icon: Icons.rotate_right_rounded, onTap: onTurn, expand: true)),
            const SizedBox(width: 10),
          ],
          Expanded(child: PillButton(label: 'Tip out', icon: Icons.move_up_rounded, onTap: canTip ? onTip : null, expand: true)),
        ],
      ),
    );
  }
}
