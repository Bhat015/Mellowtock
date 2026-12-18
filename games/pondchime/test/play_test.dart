import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pondchime/game.dart';
import 'package:pondchime/journal.dart';
import 'package:pondchime/main.dart';
import 'package:pondchime/sound.dart';
import 'package:pondchime/surface.dart';
import 'package:pondchime/water.dart';

class Notes extends Chimes {
  Notes() : super.silent();
  final pitches = <int>[];
  int stops = 0;
  @override
  void note(int pitch, {bool downbeat = false}) => pitches.add(pitch);
  @override
  void silence() => stops++;
}

Future<void> launch(
  WidgetTester t,
  Journal journal, {
  Size size = const Size(390, 844),
  double scale = 1,
  Notes? notes,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await t.pumpWidget(Pondchime(journal, notes ?? Chimes.silent()));
  await t.pump();
}

Future<void> tap(WidgetTester t, String label) async {
  await t.tap(find.text(label));
  await t.pump();
}

Future<void> icon(WidgetTester t, String label) async {
  await t.tap(find.byTooltip(label));
  await t.pump();
}

Offset pad(WidgetTester t, int i) {
  final board = find.byType(PondSurface);
  final p = t.widget<PondSurface>(board).pond;
  return t.getTopLeft(board) + position(p.pads[i], t.getSize(board));
}

Future<void> trace(WidgetTester t, List<int> route) async {
  for (final i in route) {
    await t.tapAt(pad(t, i));
    await t.pump();
  }
}

Future<void> frames(WidgetTester t, int count) async {
  for (int i = 0; i < count; i++) {
    await t.pump(const Duration(milliseconds: 70));
  }
}

void main() {
  testWidgets('close, hear the route in order, pause, change tempo and remix', (
    t,
  ) async {
    final j = Journal.memory();
    final sound = Notes();
    await launch(t, j, notes: sound);
    await tap(t, 'Start sailing');
    await trace(t, [2, 1, 0, 2]);
    expect(sound.pitches, [3, 2, 0, 3]);
    expect(j.song(campaign.first), [2, 1, 0]);
    expect(j.unlocked, 1);
    expect(find.textContaining('Pearl earned'), findsOneWidget);
    await frames(t, 10);
    expect(sound.pitches.last, 2);
    await icon(t, 'Pause');
    await frames(t, 12);
    expect(sound.pitches, hasLength(5));
    await tap(t, 'Gentle');
    await icon(t, 'Listen');
    await frames(t, 8);
    expect(sound.pitches.last, 0);
    await tap(t, 'Remix');
    await trace(t, [0, 1, 2, 0]);
    expect(j.song(campaign.first), [0, 1, 2]);
    await tap(t, 'Next pond');
    expect(find.text('Reed Tip'), findsOneWidget);
    await trace(t, [0, 1, 2, 3, 0]);
    expect(j.pearl(campaign[1]), isFalse);
    expect(j.unlocked, 2);
  });

  testWidgets(
    'draft persists across Back and an invalid close remains editable',
    (t) async {
      final j = Journal.memory();
      await launch(t, j);
      await tap(t, 'Start sailing');
      await trace(t, [2, 0, 2]);
      expect(find.text('Visit at least three lilies.'), findsOneWidget);
      await icon(t, 'Back');
      await tap(t, 'Continue  ·  1');
      expect(j.draft(campaign.first), [2, 0]);
      await tap(t, 'Undo');
      expect(j.draft(campaign.first), [2]);
      await tap(t, 'Hint');
      expect(find.text('Sail to the glowing lily.'), findsOneWidget);
      await tap(t, 'Clear');
      expect(find.text('Sail to the glowing lily.'), findsNothing);
      expect(j.draft(campaign.first), isEmpty);
    },
  );

  testWidgets(
    'drag after lifting, ignore a second finger and cancel after Back',
    (t) async {
      final j = Journal.memory();
      await launch(t, j);
      await tap(t, 'Start sailing');
      await trace(t, [0]);
      final gesture = await t.startGesture(pad(t, 0));
      await t.tapAt(pad(t, 2));
      expect(j.draft(campaign.first), [0]);
      await gesture.moveTo(pad(t, 1));
      await t.pump();
      expect(j.draft(campaign.first), [0, 1]);
      await icon(t, 'Back');
      await gesture.moveBy(const Offset(54, 45));
      await gesture.up();
      await t.pump();
      expect(t.takeException(), isNull);
      expect(j.draft(campaign.first), [0, 1]);
    },
  );

  testWidgets('finish all 36 with continuous strokes on a small phone', (
    t,
  ) async {
    final j = Journal.memory();
    await launch(t, j, size: const Size(320, 568));
    await tap(t, 'Start sailing');
    for (final (i, p) in campaign.indexed) {
      expect(find.text(p.title), findsOneWidget);
      final route = p.solution;
      final drag = await t.startGesture(pad(t, route.first));
      for (final k in [...route.skip(1), route.first]) {
        await t.pump(const Duration(milliseconds: 40));
        await drag.moveTo(pad(t, k));
      }
      await drag.up();
      await t.pump();
      expect(j.song(p), route, reason: p.id);
      expect(j.pearl(p), isTrue);
      expect(t.takeException(), isNull);
      if (i < campaign.length - 1) await tap(t, 'Next pond');
    }
    await tap(t, 'Songbook');
    expect(find.text('36 / 36 SONGS'), findsOneWidget);
  });

  testWidgets('help, mute, reduced motion and alternate starting pad hint', (
    t,
  ) async {
    final j = Journal.memory()..saveSong(campaign[0], [0, 1, 2]);
    final sound = Notes();
    await launch(t, j, notes: sound);
    await icon(t, 'Settings');
    await tap(t, 'Reduce motion');
    await tap(t, 'Sound');
    expect(j.reduced, isTrue);
    expect(j.sound, isFalse);
    await icon(t, 'Back');
    await tap(t, 'Continue  ·  2');
    await tap(t, 'Help');
    await t.pumpAndSettle();
    await tap(t, 'Got it');
    await t.pumpAndSettle();
    await trace(t, [3]);
    await tap(t, 'Hint');
    expect(t.widget<PondSurface>(find.byType(PondSurface)).hint, isNotNull);
    await trace(t, [0, 1, 3]);
    await frames(t, 15);
    expect(find.text('Next pond'), findsOneWidget);
    expect(sound.pitches, isEmpty);
    await icon(t, 'Unmute');
    await frames(t, 10);
    expect(sound.pitches, isNotEmpty);
  });

  testWidgets(
    'concert transitions to next saved tune, stops and leaves edits alone',
    (t) async {
      final j = Journal.memory()..setReduced(true);
      for (final p in campaign.take(2)) {
        j.saveSong(p, p.solution);
      }
      j.saveDraft(campaign.first, [2]);
      await launch(t, j);
      await tap(t, 'Songbook');
      await tap(t, 'Play all songs');
      expect(find.text('First Ripple'), findsOneWidget);
      await frames(t, 56);
      expect(find.text('Reed Tip'), findsOneWidget);
      await frames(t, 56);
      expect(find.text('Play all songs'), findsOneWidget);
      await tap(t, 'First Ripple');
      await tap(t, 'Remix');
      expect(t.widget<PondSurface>(find.byType(PondSurface)).route, [2]);
      await icon(t, 'Back');
      expect(find.text('Play all songs'), findsOneWidget);
    },
  );

  testWidgets('daily song and backgrounding do not advance the campaign', (
    t,
  ) async {
    final j = Journal.memory();
    final sound = Notes();
    await launch(t, j, notes: sound);
    await tap(t, 'Daily pond');
    final p = t.widget<PondSurface>(find.byType(PondSurface)).pond;
    await trace(t, [...p.solution, p.solution.first]);
    expect(j.unlocked, 0);
    expect(j.song(p), p.solution);
    final old = sound.pitches.length;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await frames(t, 20);
    expect(sound.pitches, hasLength(old));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await frames(t, 12);
    expect(sound.pitches.length, greaterThan(old));
    await tap(t, 'Home');
    await tap(t, 'Daily pond');
    expect(find.text('Remix'), findsOneWidget);
    await icon(t, 'Back');
  });

  for (final size in [
    const Size(320, 568),
    const Size(768, 1024),
    const Size(844, 390),
  ]) {
    testWidgets('last pond and large text controls fit $size', (t) async {
      final j = Journal.memory();
      for (final p in campaign.take(campaign.length - 1)) {
        j.saveSong(p, p.solution);
      }
      await launch(t, j, size: size, scale: 1.45);
      await t.ensureVisible(find.text('Continue  ·  36'));
      await t.pump();
      await tap(t, 'Continue  ·  36');
      expect(find.text(campaign.last.title), findsOneWidget);
      expect(find.textContaining('visit pink lotuses'), findsOneWidget);
      expect(
        t.getSize(find.byType(PondSurface)).width,
        greaterThanOrEqualTo(140),
      );
      expect(t.takeException(), isNull);
    });
  }
}
