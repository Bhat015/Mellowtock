import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tidy_tuck/game/game.dart';
import 'package:tidy_tuck/services/progress.dart';

void main() {
  final campaign = parseCampaign(File('assets/levels/campaign.json').readAsStringSync());
  Level box(int room, int n) => campaign[room * boxesPerRoom + n - 1];

  late Progress progress;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = Progress(await SharedPreferences.getInstance());
  });

  test('new players start with three hints and the first box open', () {
    expect(progress.hints, 3);
    expect(progress.roomUnlocked(0), isTrue);
    expect(progress.roomUnlocked(1), isFalse);
    expect(progress.openBoxes(0), {1, 2});
    expect(progress.nextBoxId(), 'kitchen-01');
  });

  test('every third new box earns a hint, up to the cap', () {
    for (var n = 1; n <= 9; n++) {
      progress.recordTucked(box(0, n), usedHint: false);
    }
    expect(progress.hints, 5); // 3 + 3 earned, capped at 5
    // Replaying a tucked box earns nothing.
    final again = progress.recordTucked(box(0, 1), usedHint: false);
    expect(again.firstTime, isFalse);
    expect(again.hintEarned, isFalse);
  });

  test('neat stars only without hints, and are never lost', () {
    final r = progress.recordTucked(box(0, 1), usedHint: true);
    expect(r.neat, isFalse);
    final r2 = progress.recordTucked(box(0, 1), usedHint: false);
    expect(r2.newNeat, isTrue);
    final r3 = progress.recordTucked(box(0, 1), usedHint: true);
    expect(r3.neat, isTrue);
    expect(r3.newNeat, isFalse);
  });

  test('fourteen boxes open the next room', () {
    TuckResult? last;
    for (var n = 1; n <= unlockThreshold; n++) {
      last = progress.recordTucked(box(0, n), usedHint: false);
    }
    expect(last!.roomOpened, 1);
    expect(progress.roomUnlocked(1), isTrue);
    expect(progress.openBoxes(0), {for (var n = 1; n <= 16; n++) n});
  });

  test('daily streak counts consecutive days and survives until the day ends', () {
    final today = DateTime.utc(2026, 12, 10);
    String key(int back) => dailyKey(today.subtract(Duration(days: back)));
    for (final back in [3, 2, 1]) {
      progress.recordTucked(box(1, 1), usedHint: false, dayKey: key(back));
    }
    expect(progress.dailyStreak(key(0)), 3); // not yet played today: still 3
    final r = progress.recordTucked(box(1, 2), usedHint: false, dayKey: key(0));
    expect(r.streak, 4);
  });

  test('hint top-up, spending and the one-time purchase gift', () {
    expect(progress.spendHint(), isTrue);
    expect(progress.spendHint(), isTrue);
    expect(progress.spendHint(), isTrue);
    expect(progress.spendHint(), isFalse);
    progress.dailyTopUp('2026-12-10');
    expect(progress.hints, Progress.dailyHintFloor);
    progress.spendHint();
    progress.dailyTopUp('2026-12-10'); // same day: no second top-up
    expect(progress.hints, Progress.dailyHintFloor - 1);
    expect(progress.grantPurchaseBonus(), isTrue);
    expect(progress.grantPurchaseBonus(), isFalse);
    expect(progress.hints, Progress.dailyHintFloor - 1 + Progress.removeAdsBonusHints);
  });

  test('drafts round-trip and finishing clears them', () async {
    final l = box(0, 3);
    final board = BoardState(l);
    final s = l.solution.first;
    board.setRotation(s.pieceId, s.rot);
    expect(board.place(s.pieceId, s.x, s.y), isTrue);
    progress.saveDraft(l.id, board.snapshot());
    final restored = BoardState(l, from: progress.draft(l.id));
    expect(restored.placementOf(s.pieceId), board.placementOf(s.pieceId));
    progress.recordTucked(l, usedHint: false);
    expect(progress.draft(l.id), isNull);
  });

  test('settings persist and start over keeps them', () async {
    progress.setSetting('tap_to_place', true);
    progress.recordTucked(box(0, 1), usedHint: false);
    await progress.startOver();
    expect(progress.totalTucked, 0);
    final reloaded = Progress(await SharedPreferences.getInstance());
    expect(reloaded.tapToPlace, isTrue);
    expect(reloaded.totalTucked, 0);
  });
}
