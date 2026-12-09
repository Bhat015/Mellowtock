import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';
import 'package:pocket_mayhem/services/game_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<List<Object>> arrangement(List<Placement> placements) => placements
    .map((p) => <Object>[p.gadgetId, p.socketIndex, p.rotationIndex])
    .toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<GameStore> createStore([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    final store = GameStore(await SharedPreferences.getInstance());
    addTearDown(store.dispose);
    return store;
  }

  GameStore reopen(GameStore store) {
    final restored = GameStore(store.prefs);
    addTearDown(restored.dispose);
    return restored;
  }

  test('new player starts at the tutorial with later puzzles locked', () async {
    final store = await createStore();
    expect(store.completed, 0);
    expect(store.totalStars, 0);
    expect(store.nextIndex, 0);
    expect(store.isUnlocked(0), isTrue);
    expect(store.isUnlocked(1), isFalse);
    expect(
      arrangement(store.draft(levels.first)),
      arrangement(levels.first.initialPlacements),
    );
  });

  test(
    'win restores progress, unlocks next puzzle, and clears its draft',
    () async {
      final store = await createStore();
      final level = levels.first;
      await store.saveDraft(level, [const Placement('ramp', 1, 0)]);
      await store.recordWin(level, 2, 3.25);
      expect(store.prefs.containsKey('draft.${level.id}'), isFalse);
      final restored = reopen(store);
      expect(restored.stars[level.id], 2);
      expect(restored.bestTimes[level.id], 3.25);
      expect(restored.completed, 1);
      expect(restored.totalStars, 2);
      expect(restored.nextIndex, 1);
      expect(restored.isUnlocked(1), isTrue);
      expect(restored.isUnlocked(2), isFalse);
    },
  );

  test('replay cannot lose earned stars or replace a better time', () async {
    final store = await createStore();
    final level = levels.first;
    await store.recordWin(level, 3, 2.5);
    await store.recordWin(level, 1, 8);
    expect(store.stars[level.id], 3);
    expect(store.bestTimes[level.id], 2.5);
    await store.recordWin(level, 2, 2);
    final restored = reopen(store);
    expect(restored.stars[level.id], 3);
    expect(restored.bestTimes[level.id], 2);
    expect(restored.completed, 1);
  });

  test(
    'daily completion does not unlock campaign or delete its draft',
    () async {
      final store = await createStore();
      final level = levels.first;
      final draft = [const Placement('ramp', 2, 1)];
      await store.saveDraft(level, draft);
      await store.recordWin(level, 3, 2, daily: true);
      final restored = reopen(store);
      expect(restored.dailyComplete, isTrue);
      expect(restored.completed, 0);
      expect(restored.isUnlocked(1), isFalse);
      expect(arrangement(restored.draft(level)), arrangement(draft));
    },
  );

  test('sound, haptics, and reduced motion survive reopening', () async {
    final store = await createStore();
    await store.setOption('sound', false);
    await store.setOption('haptics', false);
    await store.setOption('reducedMotion', true);
    final restored = reopen(store);
    expect(restored.sound, isFalse);
    expect(restored.haptics, isFalse);
    expect(restored.reducedMotion, isTrue);
  });

  test(
    'multi-prop drafts restore exact placements without aliasing level data',
    () async {
      final store = await createStore();
      final level = levels.firstWhere((level) => level.gadgets.length > 1);
      final original = arrangement(level.initialPlacements);
      await store.saveDraft(level, level.solution);
      final restored = reopen(store);
      expect(arrangement(restored.draft(level)), arrangement(level.solution));
      final mutableDraft = restored.draft(level);
      mutableDraft.clear();
      expect(arrangement(level.initialPlacements), original);
      expect(arrangement(restored.draft(level)), arrangement(level.solution));
    },
  );

  for (final badProgress in ['{broken', '[]', 'null', '"old format"']) {
    test(
      'unreadable progress $badProgress cannot block a fresh game',
      () async {
        final store = await createStore({'progress.v1': badProgress});
        expect(store.completed, 0);
        expect(store.nextIndex, 0);
        expect(store.isUnlocked(0), isTrue);
      },
    );
  }

  test(
    'one malformed progress record does not discard later valid records',
    () async {
      final store = await createStore({
        'progress.v1': jsonEncode({
          '${levels[0].id}': {'stars': 2, 'time': 3.5},
          '${levels[1].id}': {'stars': 'broken', 'time': []},
          '${levels[2].id}': {'stars': 3, 'time': 4.0},
        }),
      });
      expect(store.stars[levels[0].id], 2);
      expect(store.stars[levels[1].id] ?? 0, 0);
      expect(store.stars[levels[2].id], 3);
      expect(store.bestTimes[levels[2].id], 4);
    },
  );

  final invalidDrafts = <String, Object>{
    'missing gadget': [],
    'unknown gadget': [
      ['old-gadget', 0, 0],
    ],
    'socket beyond board': [
      ['ramp', 999, 0],
    ],
    'negative socket': [
      ['ramp', -1, 0],
    ],
    'invalid orientation': [
      ['ramp', 0, 99],
    ],
    'wrong field types': [
      ['ramp', 'one', 0],
    ],
    'short row': [
      ['ramp'],
    ],
    'non-list format': {'ramp': 1},
  };
  for (final entry in invalidDrafts.entries) {
    test(
      'draft ${entry.key} falls back to authored playable arrangement',
      () async {
        final level = levels.first;
        final store = await createStore({
          'draft.${level.id}': jsonEncode(entry.value),
        });
        final draft = store.draft(level);
        expect(arrangement(draft), arrangement(level.initialPlacements));
        expect(() => level.resolveParts(draft), returnsNormally);
      },
    );
  }

  test(
    'malformed draft JSON falls back without losing earned progress',
    () async {
      final level = levels.first;
      final store = await createStore({
        'draft.${level.id}': '{broken',
        'progress.v1': jsonEncode({
          '${level.id}': {'stars': 3, 'time': 2.5},
        }),
      });
      expect(
        arrangement(store.draft(level)),
        arrangement(level.initialPlacements),
      );
      expect(store.completed, 1);
      expect(store.stars[level.id], 3);
    },
  );

  test(
    'duplicate occupied sockets in a multi-prop draft are rejected',
    () async {
      final level = levels.firstWhere((level) => level.gadgets.length > 1);
      final store = await createStore({
        'draft.${level.id}': jsonEncode([
          for (final gadget in level.gadgets) [gadget.id, 0, 0],
        ]),
      });
      expect(
        arrangement(store.draft(level)),
        arrangement(level.initialPlacements),
      );
    },
  );
}
