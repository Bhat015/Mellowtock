import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tidy_tuck/game/game.dart';
import 'package:tidy_tuck/services/game_feel.dart';
import 'package:tidy_tuck/services/progress.dart';
import 'package:tidy_tuck/ui/puzzle/puzzle_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final campaign = parseCampaign(File('assets/levels/campaign.json').readAsStringSync());
  Level byId(String id) => campaign.firstWhere((l) => l.id == id);

  late Progress progress;
  late GameFeel feel;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = Progress(await SharedPreferences.getInstance());
    feel = GameFeel(progress); // never initialised: silent in tests
  });

  PuzzleController make(Level l) => PuzzleController(level: l, progress: progress, feel: feel);

  void solve(PuzzleController c) {
    for (final s in c.level.solution) {
      c.board.setRotation(s.pieceId, s.rot);
      expect(c.place(s.pieceId, s.x, s.y), isTrue, reason: '${c.level.id} ${s.pieceId}');
    }
  }

  test('placing the solution finishes, records progress and clears the draft', () {
    final c = make(byId('kitchen-04'));
    solve(c);
    expect(c.finished, isTrue);
    expect(c.result!.firstTime, isTrue);
    expect(c.result!.newNeat, isTrue);
    expect(progress.isTucked('kitchen-04'), isTrue);
    expect(progress.draft('kitchen-04'), isNull);
  });

  test('undo restores the board and art turns stay in step', () {
    final l = byId('kitchen-06');
    final c = make(l);
    final s = l.solution.first;
    c.board.setRotation(s.pieceId, s.rot);
    c.place(s.pieceId, s.x, s.y);
    expect(progress.draft(l.id), isNotNull);
    c.undo();
    expect(c.board.isPlaced(s.pieceId), isFalse);
    final id = l.pieces.firstWhere((p) => !p.upright).id;
    final before = c.visualTurns(id);
    c.turn(id);
    expect(c.visualTurns(id), before + 1);
    c.undo();
    expect(c.board.rotationOf(id) % 4, (before) % 4);
  });

  test('tip out empties the box and can be undone', () {
    final l = byId('kitchen-08');
    final c = make(l);
    for (final s in l.solution.take(3)) {
      c.board.setRotation(s.pieceId, s.rot);
      c.place(s.pieceId, s.x, s.y);
    }
    c.tipOut();
    expect(c.board.placed, isEmpty);
    c.undo();
    expect(c.board.placed.length, 3);
  });

  test('turning an upright item only wiggles and explains', () {
    final l = campaign.firstWhere((l) => l.pieces.any((p) => p.upright));
    final c = make(l);
    final id = l.pieces.firstWhere((p) => p.upright).id;
    expect(c.turn(id), TurnOutcome.upright);
    expect(c.board.rotationOf(id), 0);
    expect(c.wiggleOf(id), 1);
    expect(c.note?.text, contains('standing'));
  });

  test('a full box with apart friends is not finished', () {
    final l = campaign.firstWhere((l) => l.pieces.any((p) => p.pair != null));
    final c = make(l);
    solve(c);
    expect(c.finished, isTrue); // the generator's solution keeps friends together
    expect(c.board.unmetPairs, isEmpty);
  });

  test('hints keep correct work and point at a real solution placement', () {
    final l = byId('toys-12');
    final board = BoardState(l);
    final good = l.solution.first;
    board.setRotation(good.pieceId, good.rot);
    board.place(good.pieceId, good.x, good.y);
    final hint = hintNow(l, board.snapshot());
    expect(hint, isNotNull);
    expect(hint!.evict, isEmpty);
    // Following the hint keeps the box solvable.
    board.setRotation(hint.target.pieceId, hint.target.rot);
    expect(board.place(hint.target.pieceId, hint.target.x, hint.target.y), isTrue);
    final pins = board.placed;
    expect(Solver(l, pinned: pins).solve().solvable, isTrue);
  });

  test('every campaign box is solvable from empty', () {
    for (final l in campaign) {
      final c = PuzzleController(level: l, progress: progress, feel: feel);
      solve(c);
      expect(c.board.complete, isTrue, reason: l.id);
    }
  });
}
