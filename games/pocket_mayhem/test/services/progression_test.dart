import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';
import 'package:pocket_mayhem/services/game_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

// These are storage fixtures, not campaign content or physics solution claims.
GameLevel fixture(int id, {MasteryGoal? craftGoal, MasteryGoal? remixGoal}) =>
    GameLevel(
      id: id,
      title: 'Storage fixture $id',
      subtitle: 'Persistence only',
      worldIndex: id <= 144 ? (id - 1) ~/ 24 : 0,
      source: const Vec2(10, 10),
      goal: const RectBounds(200, 400, 80, 70),
      gadgets: const [Gadget(id: 'ramp', kind: PartKind.ramp)],
      sockets: const [Vec2(100, 200), Vec2(200, 300)],
      initialPlacements: const [Placement('ramp', 0, 0)],
      solution: const [Placement('ramp', 1, 1)],
      craftGoal: craftGoal,
      remixGoal: remixGoal,
    );

class FalliblePreferences implements SharedPreferences {
  final SharedPreferences delegate;
  int remainingFailures;
  final String? failedKey;
  final bool throws;

  FalliblePreferences(
    this.delegate, {
    this.remainingFailures = 1,
    this.failedKey,
    this.throws = false,
  });

  bool _fails(String key) {
    if (remainingFailures <= 0 || (failedKey != null && failedKey != key)) {
      return false;
    }
    remainingFailures--;
    if (throws) throw StateError('Simulated disk failure');
    return true;
  }

  @override
  Object? get(String key) => delegate.get(key);
  @override
  Set<String> getKeys() => delegate.getKeys();
  @override
  Future<bool> setString(String key, String value) async =>
      _fails(key) ? false : delegate.setString(key, value);
  @override
  Future<bool> setBool(String key, bool value) async =>
      _fails(key) ? false : delegate.setBool(key, value);
  @override
  Future<bool> remove(String key) async =>
      _fails(key) ? false : delegate.remove(key);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final campaign = List.generate(144, (index) => fixture(index + 1));
  final daily = List.generate(30, (index) => fixture(index + 1001));
  var now = DateTime.utc(2026, 12, 9, 12);

  Future<GameStore> create({
    Map<String, Object> values = const {},
    List<GameLevel>? installed,
    List<GameLevel>? catalog,
    String version = 'v1',
  }) async {
    SharedPreferences.setMockInitialValues(values);
    final store = GameStore(
      await SharedPreferences.getInstance(),
      campaign: installed ?? campaign,
      dailyCatalog: catalog ?? daily,
      dailyCatalogVersion: version,
      clock: () => now,
    );
    addTearDown(store.dispose);
    return store;
  }

  GameStore reopen(
    GameStore previous, {
    List<GameLevel>? catalog,
    String? version,
  }) {
    final result = GameStore(
      previous.prefs,
      campaign: previous.campaign,
      dailyCatalog: catalog ?? previous.dailyCatalog,
      dailyCatalogVersion: version ?? previous.dailyCatalogVersion,
      clock: () => now,
    );
    addTearDown(result.dispose);
    return result;
  }

  Map<String, Object> oldWins(int count) => {
    'progress.v1': jsonEncode({
      for (var id = 1; id <= count; id++)
        '$id': {'stars': 3, 'time': id / 10 + 1},
    }),
  };

  setUp(() {
    now = DateTime.utc(2026, 12, 9, 12);
  });

  test(
    'migration preserves all 24 old wins, times and drafts without fake mastery',
    () async {
      final values = oldWins(24)
        ..addAll({
          'draft.8': jsonEncode([
            ['ramp', 1, 2],
          ]),
          'sound': false,
          'haptics': false,
          'reducedMotion': true,
        });
      final store = await create(values: values);
      expect(store.completed, 24);
      expect(store.totalStars, 72);
      expect(store.totalBadges, 24);
      expect(store.totalMastery, 0);
      expect(store.isWorldUnlocked(1), isTrue);
      expect(store.nextIndex, 24);
      expect(store.draft(campaign[7]).single.rotationIndex, 2);
      await store.migrateLegacyProgress();
      expect(store.prefs.getString('progress.v1'), isNotNull);
      final migrated = jsonDecode(store.prefs.getString('progress.v2')!);
      expect(migrated['version'], 2);
      expect(migrated['levels'].length, 24);
      final restored = reopen(store);
      for (var id = 1; id <= 24; id++) {
        expect(restored.isCompleted(id), isTrue);
        expect(restored.bestTimes[id], closeTo(id / 10 + 1, .00001));
        expect(restored.masteryFor(id), isEmpty);
      }
      expect(restored.draft(campaign[7]).single.socketIndex, 1);
      expect(restored.sound, isFalse);
      expect(restored.haptics, isFalse);
      expect(restored.reducedMotion, isTrue);
    },
  );

  test(
    'v1 downgrade progress merges with v2 while mastery remains independent',
    () async {
      final store = await create(
        values: {
          'progress.v1': jsonEncode({
            '1': {'stars': 3, 'time': 8},
            '2': {'stars': 1, 'time': 6},
            '900': {'stars': 3, 'time': 5},
          }),
          'progress.v2': jsonEncode({
            'version': 2,
            'levels': {
              '1': {
                'completed': true,
                'legacyStars': 1,
                'bestTime': 3,
                'masteryIds': ['craft'],
              },
              '2': {'completed': false, 'legacyStars': 0, 'masteryIds': []},
              '3': {
                'completed': false,
                'legacyStars': 0,
                'masteryIds': ['craft', 'remix'],
              },
              '4': {
                'completed': true,
                'legacyStars': 1,
                'masteryIds': ['remix', 4, 'bad space'],
              },
              '5': {'completed': 'broken'},
            },
          }),
        },
      );
      expect(store.completed, 3);
      expect(store.bestTimes[1], 3);
      expect(store.badgeCount(1), 2);
      expect(store.craftComplete(1), isTrue);
      expect(store.isCompleted(2), isTrue);
      expect(store.masteryFor(3), isEmpty);
      expect(store.masteryFor(4), {'remix'});
      expect(store.isCompleted(5), isFalse);
      await store.migrateLegacyProgress();
      final saved = jsonDecode(store.prefs.getString('progress.v2')!);
      expect(saved['levels']['900']['completed'], isTrue);
      expect(
        store.completed,
        3,
        reason: 'Unknown content is preserved, not counted.',
      );
    },
  );

  test(
    'corrupt v2 and wrong preference types leave valid v1 playable',
    () async {
      final store = await create(
        values: {
          ...oldWins(1),
          'progress.v2': '{bad',
          'sound': 'yes',
          'music': 7,
          'haptics': 'false',
          'reducedMotion': 1,
          'daily.history.v1': true,
          'cosmetics.v1': '[]',
        },
      );
      expect(store.completed, 1);
      expect(store.sound, isTrue);
      expect(store.music, isTrue);
      expect(store.haptics, isTrue);
      expect(store.reducedMotion, isFalse);
      expect(store.selectedCosmetic.id, 'classic');
      await store.recordWin(campaign[1], 1, 4);
      expect(reopen(store).completed, 2);
    },
  );

  test(
    'Continue prioritizes unsolved puzzles then authored unfinished mastery',
    () async {
      const goal = MasteryGoal(
        id: 'fixture',
        title: 'Fixture goal',
        description: 'Persistence only',
        solution: [Placement('ramp', 1, 1)],
      );
      final installed = [
        fixture(1),
        fixture(2, craftGoal: goal),
        fixture(3, remixGoal: goal),
      ];
      final store = await create(values: oldWins(2), installed: installed);
      expect(
        store.nextIndex,
        2,
        reason: 'Unsolved campaign progress comes first.',
      );
      await store.recordWin(installed[2], 1, 4);
      expect(
        store.nextIndex,
        1,
        reason: 'Skip solved levels without an authored objective.',
      );
      await store.recordWin(installed[1], 1, 4, craft: true);
      expect(store.nextIndex, 2);
      await store.recordWin(installed[2], 1, 4, remix: true);
      expect(
        store.nextIndex,
        0,
        reason: 'All installed goals have been earned.',
      );
    },
  );

  test('bad timing data cannot erase a valid completion', () async {
    final store = await create(
      values: {
        'progress.v1': jsonEncode({
          '1': {'stars': 2, 'time': -4},
          '2': {'stars': 1, 'time': 'broken'},
        }),
      },
    );
    expect(store.completed, 2);
    expect(store.bestTimes, isEmpty);
    await store.migrateLegacyProgress();
    expect(reopen(store).completed, 2);
  });

  test(
    'inconsistent v2 stars cannot promote an incomplete save on migration',
    () async {
      final store = await create(
        values: {
          'progress.v2': jsonEncode({
            'version': 2,
            'levels': {
              '1': {
                'completed': false,
                'legacyStars': 3,
                'bestTime': 4,
                'masteryIds': ['craft'],
              },
            },
          }),
        },
      );
      expect(store.completed, 0);
      await store.migrateLegacyProgress();
      final restored = reopen(store);
      expect(restored.completed, 0);
      expect(restored.totalStars, 0);
      expect(restored.totalMastery, 0);
    },
  );

  test(
    'Craft and Remix accumulate across separate wins without losing a best time',
    () async {
      final store = await create(values: oldWins(1));
      await store.recordWin(campaign.first, 1, 8, craft: true);
      await store.recordWin(campaign.first, 1, 6, remix: true);
      await store.recordWin(campaign.first, 1, 9);
      final restored = reopen(store);
      expect(restored.completed, 1);
      expect(restored.stars[1], 3);
      expect(restored.badgeCount(1), 3);
      expect(restored.totalMastery, 2);
      expect(restored.bestTimes[1], closeTo(1.1, .00001));
      expect(
        () => restored.masteryFor(1).add('forged'),
        throwsUnsupportedError,
      );
    },
  );

  test(
    '18 ordinary completions unlock next world without needing mastery',
    () async {
      final store = await create(values: oldWins(17));
      expect(store.isWorldUnlocked(1), isFalse);
      expect(store.isUnlocked(24), isFalse);
      await store.recordWin(campaign[17], 1, 4);
      expect(store.isWorldUnlocked(1), isTrue);
      expect(store.isUnlocked(24), isTrue);
      expect(store.isUnlocked(25), isFalse);
      expect(
        store.isUnlocked(18),
        isTrue,
        reason: 'The first world remains playable.',
      );
      expect(store.worldProgress(0).finished, isFalse);
      expect(store.worldProgress(0).target, 24);
      expect(store.totalMastery, 0);
      await store.recordWin(campaign[24], 1, 4);
      expect(store.isUnlocked(25), isTrue);
      expect(store.isWorldUnlocked(2), isFalse);
    },
  );

  test(
    'all six worlds unlock by previous-world completion, not global count',
    () async {
      final store = await create();
      for (var world = 0; world < 6; world++) {
        expect(store.isWorldUnlocked(world), isTrue);
        for (var offset = 0; offset < 18; offset++) {
          await store.recordWin(campaign[world * 24 + offset], 1, 3);
        }
        expect(store.worldProgress(world).completed, 18);
      }
      expect(store.completed, 108);
      expect(store.isWorldUnlocked(6), isFalse);
      expect(store.isUnlocked(-1), isFalse);
      expect(store.isUnlocked(144), isFalse);
    },
  );

  test(
    'unshipped worlds stay unavailable and saved holes do not lock earned levels',
    () async {
      final store = await create(
        installed: campaign.take(24).toList(),
        values: {
          'progress.v1': jsonEncode({
            '3': {'stars': 1, 'time': 4},
          }),
        },
      );
      expect(store.isUnlocked(2), isTrue);
      expect(store.isUnlocked(1), isFalse);
      expect(store.nextIndex, 0);
      expect(store.worldProgress(1).available, 0);
      expect(store.isWorldUnlocked(1), isFalse);
      expect(store.worldProgress(1).finished, isFalse);
    },
  );

  test(
    'daily uses a separate 30-puzzle rotation, UTC dates and nonnegative rollback',
    () async {
      final store = await create();
      expect(store.dailyForDate(DateTime.utc(2026))!.level.id, 1001);
      expect(store.dailyForDate(DateTime.utc(2026, 1, 30))!.level.id, 1030);
      expect(store.dailyForDate(DateTime.utc(2026, 1, 31))!.level.id, 1001);
      expect(store.dailyForDate(DateTime.utc(2025, 12, 31))!.level.id, 1030);
      final utc = store.dailyForDate(DateTime.parse('2026-03-08T01:00:00Z'))!;
      final offset = store.dailyForDate(
        DateTime.parse('2026-03-07T20:00:00-05:00'),
      )!;
      expect(offset.dateKey, utc.dateKey);
      expect(offset.level.id, utc.level.id);
      expect(
        store
            .dailyForDate(DateTime.parse('2026-01-02T00:30:00+05:30'))!
            .dateKey,
        '2026-01-01',
      );
    },
  );

  test(
    'a daily launched before midnight saves its original date after midnight',
    () async {
      now = DateTime.utc(2026, 12, 9, 23, 59, 59);
      final store = await create();
      final selected = store.dailyChallenge!;
      now = DateTime.utc(2026, 12, 10, 0, 0, 4);
      await store.recordDailyWin(selected, 4.5, craft: true);
      expect(store.dailyComplete, isFalse);
      expect(store.isDailyComplete(selected.date), isTrue);
      expect(store.dailyHistory.single.dateKey, '2026-12-09');
      expect(store.dailyHistory.single.levelId, selected.level.id);
      expect(store.dailyHistory.single.craft, isTrue);
      expect(store.completed, 0);
      expect(store.totalMastery, 0);
    },
  );

  test(
    'daily archive preserves missed dates and history without streak resets',
    () async {
      final store = await create();
      final old = store.dailyForDate(now.subtract(const Duration(days: 6)))!;
      await store.recordDailyWin(old, 7, craft: true);
      await store.recordDailyWin(old, 4, remix: true);
      final archive = store.dailyArchive();
      expect(archive.length, 7);
      expect(archive.first.dateKey, '2026-12-09');
      expect(archive.last.dateKey, '2026-12-03');
      expect(archive.last.completed, isTrue);
      expect(archive.take(6).every((entry) => !entry.completed), isTrue);
      now = now.add(const Duration(days: 60));
      final restored = reopen(store);
      expect(restored.dailyHistory.single.dateKey, old.dateKey);
      expect(restored.dailyHistory.single.bestTime, 4);
      expect(restored.dailyHistory.single.masteryIds, {'craft', 'remix'});
      expect(restored.dailyComplete, isFalse);
      expect(restored.dailyArchive(days: 0), isEmpty);
      expect(() => restored.dailyArchive(days: 31), throwsRangeError);
    },
  );

  test('empty catalog offers no fake daily campaign replay', () async {
    final store = await create(catalog: []);
    expect(store.dailyChallenge, isNull);
    expect(store.dailyArchive(), isEmpty);
  });

  test(
    'catalog replacement cannot turn a prior puzzle win into a new win',
    () async {
      final store = await create();
      final original = store.dailyChallenge!;
      await store.recordDailyWin(original, 4);
      final replacement = List<GameLevel>.of(daily);
      replacement[original.catalogIndex] = fixture(2001);
      final updated = reopen(store, catalog: replacement, version: 'v2');
      expect(updated.dailyComplete, isFalse);
      expect(updated.dailyHistory.single.levelId, original.level.id);
      await updated.recordDailyWin(updated.dailyChallenge!, 3);
      expect(updated.dailyHistory.length, 2);
      expect(updated.dailyComplete, isTrue);
      expect(
        updated.dailyHistory.map((entry) => entry.catalogVersion),
        containsAll(['v1', 'v2']),
      );
    },
  );

  test(
    'legacy daily flags remain history without granting a new remix completion',
    () async {
      final store = await create(
        values: {
          'daily.2026-12-09': true,
          'daily.2026-02-30': true,
          'daily.history.v1': jsonEncode({
            'version': 1,
            'records': [
              {
                'date': '2026-12-08',
                'levelId': 1001,
                'bestTime': 4,
                'masteryIds': ['craft'],
              },
              {'date': '2026-12-10', 'levelId': 'broken'},
            ],
          }),
        },
      );
      expect(store.dailyHistory.length, 2);
      expect(store.dailyHistory.first.legacy, isTrue);
      expect(store.dailyComplete, isFalse);
      await store.migrateLegacyProgress();
      expect(reopen(store).dailyHistory.length, 2);
    },
  );

  test(
    'campaign drafts and cosmetic rewards are untouched by daily play',
    () async {
      final store = await create();
      await store.saveDraft(campaign.first, campaign.first.solution);
      await store.recordDailyWin(
        store.dailyChallenge!,
        4,
        craft: true,
        remix: true,
      );
      expect(store.completed, 0);
      expect(store.totalBadges, 0);
      expect(store.draft(campaign.first).single.socketIndex, 1);
      expect(
        store.cosmetics.where((item) => item.unlocked).map((item) => item.id),
        ['classic'],
      );
    },
  );

  test(
    'earned cosmetic is visibly defined, selected locally and survives restart',
    () async {
      final store = await create(values: oldWins(5));
      expect(await store.selectCosmetic('mint'), isFalse);
      await store.recordWin(campaign[5], 1, 4);
      expect(await store.selectCosmetic('mint'), isTrue);
      expect(
        store.selectedCosmetic.biscuitColor,
        isNot(store.cosmetics.first.biscuitColor),
      );
      expect(
        store.selectedCosmetic.trailColor,
        isNot(store.cosmetics.first.trailColor),
      );
      final restored = reopen(store);
      expect(restored.selectedCosmetic.id, 'mint');
      expect(await restored.selectCosmetic('confetti'), isFalse);
      expect(await restored.selectCosmetic('unknown'), isFalse);
      expect(restored.selectedCosmetic.id, 'mint');
    },
  );

  test(
    'full-world cosmetic requires 24 ordinary solves, never mastery or attendance',
    () async {
      final store = await create(values: oldWins(23));
      expect(
        store.cosmetics.firstWhere((item) => item.id == 'honey').unlocked,
        isFalse,
      );
      await store.recordWin(campaign[23], 1, 4);
      expect(store.worldProgress(0).finished, isTrue);
      expect(
        store.cosmetics.firstWhere((item) => item.id == 'honey').unlocked,
        isTrue,
      );
      expect(store.totalMastery, 0);
    },
  );

  test('music, effects, haptics and reduced motion are independent', () async {
    final store = await create();
    await store.setOption('music', false);
    expect(store.sound, isTrue);
    await store.setOption('effects', false);
    await store.setOption('haptics', false);
    await store.setOption('reducedMotion', true);
    final restored = reopen(store);
    expect(restored.music, isFalse);
    expect(restored.effects, isFalse);
    expect(restored.haptics, isFalse);
    expect(restored.reducedMotion, isTrue);
    await expectLater(store.setOption('unknown', true), throwsArgumentError);
  });

  test(
    'queued wins and drafts keep latest progress and clear only completed drafts',
    () async {
      final store = await create();
      final firstDraft = store.saveDraft(
        campaign.first,
        campaign.first.solution,
      );
      final secondDraft = store.saveDraft(campaign[1], campaign[1].solution);
      final win = store.recordWin(campaign.first, 1, 4, craft: true);
      final option = store.setOption('music', false);
      await Future.wait([firstDraft, secondDraft, win, option]);
      await store.flush();
      final restored = reopen(store);
      expect(restored.completed, 1);
      expect(restored.craftComplete(1), isTrue);
      expect(restored.prefs.containsKey('draft.1'), isFalse);
      expect(restored.draft(campaign[1]).single.socketIndex, 1);
      expect(restored.music, isFalse);
    },
  );

  test(
    'invalid incoming wins and drafts cannot overwrite a valid save',
    () async {
      final store = await create();
      await store.saveDraft(campaign.first, campaign.first.solution);
      for (final time in [double.nan, double.infinity, -1.0]) {
        await expectLater(
          store.recordWin(campaign.first, 1, time),
          throwsArgumentError,
        );
      }
      await expectLater(
        store.recordWin(fixture(999), 1, 3),
        throwsArgumentError,
      );
      expect(
        () => store.saveDraft(campaign.first, [const Placement('ramp', 99, 0)]),
        throwsArgumentError,
      );
      expect(store.completed, 0);
      expect(store.draft(campaign.first).single.socketIndex, 1);
    },
  );

  for (final throws in [false, true]) {
    test(
      'storage ${throws ? 'exception' : 'false result'} is visible and pending writes recover',
      () async {
        SharedPreferences.setMockInitialValues({});
        final base = await SharedPreferences.getInstance();
        final unreliable = FalliblePreferences(
          base,
          failedKey: 'progress.v2',
          throws: throws,
        );
        final store = GameStore(
          unreliable,
          campaign: campaign,
          dailyCatalog: daily,
          clock: () => now,
        );
        addTearDown(store.dispose);
        await store.recordWin(campaign.first, 1, 4, craft: true);
        expect(store.completed, 1, reason: 'Do not retract the visible win.');
        expect(store.lastSaveError, isNotNull);
        expect(base.getString('progress.v2'), isNull);
        await store.recordWin(campaign[1], 1, 3, remix: true);
        expect(store.lastSaveError, isNull);
        final restored = GameStore(
          base,
          campaign: campaign,
          dailyCatalog: daily,
        );
        addTearDown(restored.dispose);
        expect(restored.completed, 2);
        expect(restored.craftComplete(1), isTrue);
        expect(restored.remixComplete(2), isTrue);
      },
    );
  }

  test('an unrelated later save retries a failed setting', () async {
    SharedPreferences.setMockInitialValues({});
    final base = await SharedPreferences.getInstance();
    final unreliable = FalliblePreferences(base, failedKey: 'music');
    final store = GameStore(
      unreliable,
      campaign: campaign,
      dailyCatalog: daily,
    );
    addTearDown(store.dispose);
    await store.setOption('music', false);
    expect(store.lastSaveError, isNotNull);
    expect(base.getBool('music'), isNull);
    await store.saveDraft(campaign.first, campaign.first.solution);
    expect(store.lastSaveError, isNull);
    expect(base.getBool('music'), isFalse);
    expect(base.getString('draft.1'), isNotNull);
  });

  test(
    'explicit retry succeeds and completion can finish after notifier disposal',
    () async {
      SharedPreferences.setMockInitialValues({});
      final base = await SharedPreferences.getInstance();
      final unreliable = FalliblePreferences(base, failedKey: 'progress.v2');
      final store = GameStore(
        unreliable,
        campaign: campaign,
        dailyCatalog: daily,
      );
      await store.recordWin(campaign.first, 1, 4);
      expect(store.lastSaveError, isNotNull);
      await store.retryPendingSaves();
      expect(store.lastSaveError, isNull);
      final pending = store.recordWin(campaign[1], 1, 3);
      store.dispose();
      await pending;
      final restored = GameStore(base, campaign: campaign);
      addTearDown(restored.dispose);
      expect(restored.completed, 2);
    },
  );
}
