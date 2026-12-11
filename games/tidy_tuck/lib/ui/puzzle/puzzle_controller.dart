import 'package:flutter/foundation.dart';

import '../../game/game.dart';
import '../../services/game_feel.dart';
import '../../services/progress.dart';

enum HintOutcome { shown, none, noTokens, busy }

/// A short message from Tuck shown over the board.
class TuckNote {
  const TuckNote(this.text, {this.pieces = const []});
  final String text;
  final List<String> pieces;
}

/// The state of one box being played: rules, undo, hints and finishing.
class PuzzleController extends ChangeNotifier {
  PuzzleController({
    required this.level,
    required this.progress,
    required this.feel,
    this.dayKey,
    BoardSnapshot? draft,
  }) : board = BoardState(level, from: draft) {
    for (final p in level.pieces) {
      _turns[p.id] = board.rotationOf(p.id);
    }
    usedHint = draft?.usedHint ?? false;
    _wasPlaced = draft != null;
  }

  final Level level;
  final Progress progress;
  final GameFeel feel;

  /// Set for a Daily Tuck box.
  final String? dayKey;
  final BoardState board;

  final List<BoardSnapshot> _undo = [];
  final Map<String, int> _turns = {};
  final Map<String, int> _pulse = {};
  final Map<String, int> _wiggle = {};
  bool usedHint = false;
  bool hintBusy = false;
  Hint? hint;
  TuckNote? note;
  int noteVersion = 0;
  String? selected;
  bool finished = false;
  TuckResult? result;
  bool _wasPlaced = false;
  int moves = 0;
  int turnsMade = 0;
  bool _disposed = false;
  int _boardRevision = 0;

  bool get canUndo => _undo.isNotEmpty && !finished;
  bool get anyPlaced => board.placed.isNotEmpty;
  bool get startedBefore => _wasPlaced;

  /// Cumulative quarter turns, so the art always spins forwards.
  int visualTurns(String id) => _turns[id] ?? 0;
  int pulseOf(String id) => _pulse[id] ?? 0;
  int wiggleOf(String id) => _wiggle[id] ?? 0;

  int cellsOf(String id) =>
      orientationsOf(level.piece(id).kind)[0].cells.length;

  void _push() {
    _undo.add(board.snapshot());
    if (_undo.length > 200) _undo.removeAt(0);
  }

  void _syncTurns() {
    for (final p in level.pieces) {
      final want = board.rotationOf(p.id);
      final cur = _turns[p.id] ?? 0;
      final delta = (want - cur) % 4;
      _turns[p.id] = cur + (delta == 3 ? -1 : delta);
    }
  }

  void _saveDraft() {
    if (finished) return;
    final unchangedTurns = level.pieces.every(
      (p) => board.rotationOf(p.id) == (p.upright ? 0 : p.startRot % 4),
    );
    if (board.placed.isEmpty && unchangedTurns && !usedHint) {
      progress.clearDraft(level.id);
    } else {
      final snapshot = board.snapshot();
      progress.saveDraft(
        level.id,
        BoardSnapshot(snapshot.placed, snapshot.rotations, usedHint: usedHint),
      );
    }
  }

  void _changed() {
    if (_disposed) return;
    _saveDraft();
    notifyListeners();
  }

  void say(String text, {List<String> pieces = const []}) {
    note = TuckNote(text, pieces: pieces);
    noteVersion++;
    if (!_disposed) notifyListeners();
  }

  void clearNote() {
    if (note == null) return;
    note = null;
    notifyListeners();
  }

  // ------------------------------------------------------------- moves

  /// Drops [id] with its top-left on (x, y). Returns false if it cannot go there.
  bool place(String id, int x, int y) {
    if (finished) return false;
    final before = board.placementOf(id);
    if (before != null && before.x == x && before.y == y) {
      _pulse[id] = pulseOf(id) + 1;
      notifyListeners();
      return true;
    }
    if (!board.fits(id, x, y)) return false;
    _push();
    board.place(id, x, y);
    moves++;
    selected = null;
    _pulse[id] = pulseOf(id) + 1;
    feel.drop(cellsOf(id));
    feel.haptic(HapticKind.place);
    _afterMove(id);
    return true;
  }

  void returnToTray(String id, {bool sound = true}) {
    if (finished || !board.isPlaced(id)) return;
    _push();
    board.remove(id);
    moves++;
    if (sound) feel.play('back');
    _afterMove(id);
  }

  TurnOutcome? turn(String id) {
    if (finished) return null;
    final def = level.piece(id);
    if (def.upright) {
      _wiggle[id] = wiggleOf(id) + 1;
      feel.play('nope');
      feel.haptic(HapticKind.nope);
      say('This one has to stay standing up.', pieces: [id]);
      return TurnOutcome.upright;
    }
    _push();
    final outcome = board.turn(id);
    _turns[id] = visualTurns(id) + 1;
    turnsMade++;
    feel.play('turn');
    if (outcome == TurnOutcome.poppedOut) {
      _wiggle[id] = wiggleOf(id) + 1;
      feel.play('back');
    }
    if (outcome == TurnOutcome.turnedInBox) _pulse[id] = pulseOf(id) + 1;
    _afterMove(id);
    return outcome;
  }

  void undo() {
    if (!canUndo) return;
    board.restore(_undo.removeLast());
    _boardRevision++;
    _syncTurns();
    hint = null;
    feel.play('back');
    _changed();
  }

  void tipOut() {
    if (finished || board.placed.isEmpty) return;
    _push();
    board.removeAll();
    _boardRevision++;
    hint = null;
    feel.play('back');
    _changed();
  }

  void select(String? id) {
    selected = selected == id ? null : id;
    if (selected != null) feel.play('pick');
    notifyListeners();
  }

  void _afterMove(String id) {
    _boardRevision++;
    _wasPlaced = true;
    final h = hint;
    if (h != null) {
      final p = board.placementOf(h.target.pieceId);
      final targetCells = h.target.cellsFor(level.piece(h.target.pieceId).kind);
      final blocked = targetCells.any((c) {
        final who = board.occupant(c.x, c.y);
        return who != null && who != h.target.pieceId;
      });
      if (p == h.target || (p != null && p != h.target) || blocked) hint = null;
    }
    if (board.complete) {
      _finish();
      return;
    }
    if (board.allPlaced && board.unmetPairs.isNotEmpty) {
      final pair = board.unmetPairs.first;
      say('These two like to sit together!', pieces: [pair.$1, pair.$2]);
    }
    _changed();
  }

  // ------------------------------------------------------------- hints

  Future<HintOutcome> requestHint() async {
    if (finished) return HintOutcome.none;
    if (hintBusy) return HintOutcome.busy;
    if (hint != null) {
      final id = hint!.target.pieceId;
      _pulse[id] = pulseOf(id) + 1;
      notifyListeners();
      return HintOutcome.shown;
    }
    if (progress.hints <= 0) return HintOutcome.noTokens;
    hintBusy = true;
    notifyListeners();
    final snapshot = board.snapshot();
    final revision = _boardRevision;
    Hint? found;
    try {
      found = await compute(_hintFor, (level, snapshot));
    } on Object {
      found = null;
    }
    hintBusy = false;
    if (_disposed) return HintOutcome.none;
    if (found == null || finished || revision != _boardRevision) {
      notifyListeners();
      return HintOutcome.none;
    }
    if (!progress.spendHint()) {
      notifyListeners();
      return HintOutcome.noTokens;
    }
    usedHint = true;
    _boardRevision++;
    final target = found.target;
    final evict = {...found.evict};
    final current = board.placementOf(target.pieceId);
    if (current != null && current != target) evict.add(target.pieceId);
    if (evict.isNotEmpty) {
      _push();
      for (final id in evict) {
        board.remove(id);
      }
      final names = evict
          .map((id) => level.piece(id).item.name.toLowerCase())
          .toSet()
          .toList();
      say(
        evict.length == 1
            ? 'I moved the ${names.first} back to make room.'
            : 'I moved a few things back to make room.',
      );
    }
    if (!board.isPlaced(target.pieceId)) {
      board.setRotation(target.pieceId, target.rot);
    }
    _syncTurns();
    hint = Hint(target, const []);
    _pulse[target.pieceId] = pulseOf(target.pieceId) + 1;
    feel.play('hint');
    _changed();
    return HintOutcome.shown;
  }

  /// Puts the hinted item exactly where the hint shows.
  bool acceptHint() {
    final h = hint;
    if (h == null) return false;
    final id = h.target.pieceId;
    if (board.isPlaced(id)) {
      _push();
      board.remove(id);
    }
    board.setRotation(id, h.target.rot);
    _syncTurns();
    return place(id, h.target.x, h.target.y);
  }

  // ------------------------------------------------------------- finish

  void _finish() {
    finished = true;
    hint = null;
    selected = null;
    note = null;
    result = progress.recordTucked(level, usedHint: usedHint, dayKey: dayKey);
    feel.haptic(HapticKind.finish);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

Hint? _hintFor((Level, BoardSnapshot) input) {
  final board = BoardState(input.$1, from: input.$2);
  return findHint(board);
}

/// Kept for tests and tools that want a hint synchronously.
@visibleForTesting
Hint? hintNow(Level level, BoardSnapshot snapshot) =>
    _hintFor((level, snapshot));
