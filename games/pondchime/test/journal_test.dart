import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pondchime/game.dart';
import 'package:pondchime/journal.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Disk {
  String? value;
  bool rejectReads = false;
  bool rejectWrites = false;
  int writes = 0;
  Completer<void>? blocked;
}

class _Store extends Fake implements SharedPreferencesAsync {
  final disk = _Disk();

  @override
  Future<String?> getString(String key) async {
    expect(key, 'pondchime.journal');
    if (disk.rejectReads) throw StateError('unavailable');
    return disk.value;
  }

  @override
  Future<void> setString(String key, String value) async {
    expect(key, 'pondchime.journal');
    disk.writes++;
    await disk.blocked?.future;
    if (disk.rejectWrites) throw StateError('full');
    disk.value = value;
  }
}

void main() {
  final first = campaign.first;
  late _Store store;
  setUp(() => store = _Store());

  test('immediate state and caller-owned lists stay independent', () {
    final journal = Journal.memory();
    expect(journal.sound, isTrue);
    expect(journal.reduced, isFalse);
    expect(journal.failed, isFalse);
    expect(journal.unlocked, 0);
    var notifications = 0;
    journal.addListener(() => notifications++);
    final route = [1, 2];
    journal.saveDraft(first, route);
    route.add(0);
    journal.draft(first).clear();
    expect(journal.draft(first), [1, 2]);
    journal.saveSong(first, route);
    route.clear();
    journal.song(first)!.clear();
    expect(journal.draft(first), isEmpty);
    expect(journal.song(first), [1, 2, 0]);
    expect(journal.pearl(first), isTrue);
    expect(journal.unlocked, 1);
    expect(notifications, 2);
  });

  test('invalid changes cannot destroy an existing song or draft', () {
    final journal = Journal.memory();
    journal.saveSong(first, first.solution);
    journal.saveDraft(first, [1]);
    journal.saveSong(first, [1, 1, 2]);
    journal.saveSong(first, [0, 1, -1]);
    journal.saveDraft(first, [0, 3]);
    expect(journal.song(first), first.solution);
    expect(journal.draft(first), [1]);
    journal.saveDraft(first, []);
    expect(journal.draft(first), isEmpty);
  });

  test(
    'persists settings, latest melody and a separate replay draft',
    () async {
      final journal = await Journal.load(preferences: store);
      journal.setReduced(true);
      journal.setSound(false);
      journal.saveSong(first, first.solution);
      journal.saveSong(first, [2, 1, 0]);
      journal.saveDraft(first, [1, 2]);
      await journal.flush();
      final reopened = await Journal.load(preferences: store);
      expect(reopened.failed, isFalse);
      expect(reopened.sound, isFalse);
      expect(reopened.reduced, isTrue);
      expect(reopened.song(first), [2, 1, 0]);
      expect(reopened.draft(first), [1, 2]);
      expect(reopened.pearl(first), isTrue);
      reopened.saveDraft(first, []);
      await reopened.flush();
      expect((await Journal.load(preferences: store)).draft(first), isEmpty);
    },
  );

  test('a pending write cannot overwrite the newer solution', () async {
    final journal = await Journal.load(preferences: store);
    store.disk.blocked = Completer<void>();
    journal.saveDraft(first, [0]);
    await Future<void>.delayed(Duration.zero);
    journal.saveDraft(first, [0, 1]);
    journal.saveSong(first, first.solution);
    await Future<void>.delayed(Duration.zero);
    expect(store.disk.writes, 1);
    store.disk.blocked!.complete();
    await journal.flush();
    expect(store.disk.writes, 2);
    final reopened = await Journal.load(preferences: store);
    expect(reopened.draft(first), isEmpty);
    expect(reopened.song(first), first.solution);
  });

  test('write failure is observable, retry commits the current page', () async {
    final journal = await Journal.load(preferences: store);
    final seen = <bool>[];
    journal.addListener(() => seen.add(journal.failed));
    store.disk.rejectWrites = true;
    journal.saveSong(first, [0, 2, 1]);
    await journal.flush();
    expect(seen.last, isTrue);
    expect(journal.unlocked, 1);
    store.disk.rejectWrites = false;
    journal.retry();
    await journal.flush();
    expect(seen.last, isFalse);
    expect((await Journal.load(preferences: store)).song(first), [0, 2, 1]);
  });

  test(
    'failed initial read preserves disk and merges edits on retry',
    () async {
      final before = await Journal.load(preferences: store);
      before.setSound(false);
      before.saveSong(first, [1, 2, 0]);
      before.saveDraft(first, [2]);
      await before.flush();
      final original = store.disk.value;
      store.disk.rejectReads = true;
      final journal = await Journal.load(preferences: store);
      expect(journal.failed, isTrue);
      journal.setReduced(true);
      journal.saveDraft(first, []);
      await journal.flush();
      expect(store.disk.value, original);
      store.disk.rejectReads = false;
      journal.retry();
      await journal.flush();
      expect(journal.failed, isFalse);
      final reopened = await Journal.load(preferences: store);
      expect(reopened.sound, isFalse);
      expect(reopened.reduced, isTrue);
      expect(reopened.draft(first), isEmpty);
      expect(reopened.song(first), [1, 2, 0]);
    },
  );

  test(
    'unknown versions and unreadable data survive edits and retry',
    () async {
      for (final raw in [
        '{"version":2,"ponds":{}}',
        '{',
        '[]',
        '{"version":1}',
      ]) {
        store.disk.value = raw;
        final journal = await Journal.load(preferences: store);
        journal.saveSong(first, first.solution);
        journal.retry();
        await journal.flush();
        expect(journal.failed, isTrue);
        expect(journal.unlocked, 1);
        expect(store.disk.value, raw);
        expect(store.disk.writes, 0);
      }
    },
  );

  test('bad routes cannot forge progress and valid drafts recover', () async {
    store.disk.value = jsonEncode({
      'version': 1,
      'sound': 'yes',
      'reduced': true,
      'ponds': {
        first.id: {
          'song': [0, 0, 1],
          'best': [1, 2, 9],
          'draft': [2, 0],
        },
        'pond-999': {
          'song': [0, 1, 2],
        },
      },
    });
    final journal = await Journal.load(preferences: store);
    expect(journal.sound, isTrue);
    expect(journal.reduced, isTrue);
    expect(journal.song(first), isNull);
    expect(journal.unlocked, 0);
    expect(journal.pearl(first), isFalse);
    expect(journal.draft(first), [2, 0]);
    expect(journal.failed, isTrue);
    journal.retry();
    await journal.flush();
    final reopened = await Journal.load(preferences: store);
    expect(reopened.failed, isFalse);
    expect(reopened.draft(first), [2, 0]);
  });

  test(
    'a longer remix keeps a previously earned pearl after relaunch',
    () async {
      final reed = campaign[1];
      final journal = await Journal.load(preferences: store);
      journal.saveSong(reed, [0, 1, 2, 3]);
      expect(journal.pearl(reed), isFalse);
      expect(journal.unlocked, 0);
      journal.saveSong(reed, reed.solution);
      journal.saveSong(reed, [3, 0, 1, 2]);
      await journal.flush();
      final reopened = await Journal.load(preferences: store);
      expect(reopened.song(reed), [3, 0, 1, 2]);
      expect(reopened.pearl(reed), isTrue);
      reopened.saveSong(first, first.solution);
      expect(reopened.unlocked, 2);
      await reopened.flush();
    },
  );

  test('the completed campaign reloads with every note in order', () async {
    final journal = await Journal.load(preferences: store);
    for (final pond in campaign) {
      journal.saveSong(pond, pond.solution);
    }
    await journal.flush();
    final reopened = await Journal.load(preferences: store);
    expect(reopened.unlocked, campaign.length);
    for (final pond in campaign) {
      expect(reopened.song(pond), pond.solution, reason: pond.id);
      expect(reopened.pearl(pond), isTrue);
    }
  });

  test(
    'one daily page rolls over at UTC midnight, preserving campaign',
    () async {
      var now = DateTime.utc(2026, 12, 18, 23, 59);
      Future<Journal> open() =>
          Journal.load(preferences: store, clock: () => now);
      final today = dailyPond(now);
      final journal = await open();
      journal.saveSong(today, today.solution);
      journal.saveDraft(today, [today.solution.first]);
      journal.saveSong(first, first.solution);
      await journal.flush();
      final reopened = await open();
      expect(reopened.song(today), today.solution);
      expect(reopened.draft(today), [today.solution.first]);
      expect(reopened.unlocked, 1);
      now = now.add(const Duration(minutes: 1));
      final tomorrow = dailyPond(now);
      expect(reopened.song(today), isNull);
      expect((await open()).draft(today), isEmpty);
      reopened.saveSong(tomorrow, tomorrow.solution);
      reopened.saveDraft(today, [0]);
      await reopened.flush();
      expect(store.disk.value, isNot(contains(today.id)));
      final next = await open();
      expect(next.song(tomorrow), tomorrow.solution);
      expect(next.song(first), first.solution);
      expect(next.unlocked, 1);
    },
  );

  test('an interrupted last save does not notify a disposed journal', () async {
    store.disk.rejectWrites = true;
    final journal = await Journal.load(preferences: store);
    journal.setSound(false);
    journal.dispose();
    await journal.flush();
    expect(store.disk.writes, 1);
  });
}
