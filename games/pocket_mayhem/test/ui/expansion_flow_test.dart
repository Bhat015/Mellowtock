import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';
import 'package:pocket_mayhem/main.dart';
import 'package:pocket_mayhem/services/game_store.dart';
import 'package:pocket_mayhem/services/monetization/monetization_controller.dart';
import 'package:pocket_mayhem/ui/contraption_painter.dart';
import 'package:pocket_mayhem/ui/game_screen.dart';
import 'package:pocket_mayhem/ui/theme.dart';
import 'package:pocket_mayhem/ui/world_style.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _frame = Duration(milliseconds: 16);

class _MonetizationSpy extends MonetizationController {
  int nextCalls = 0;
  final completions = <String>[];
  final nextFirstCompletions = <bool>[];

  @override
  bool recordLevelCompletion(String id) {
    completions.add(id);
    return true;
  }

  @override
  Future<void> beforeNextLevel({required bool firstCompletion}) async {
    nextCalls++;
    nextFirstCompletions.add(firstCompletion);
  }

  @override
  void trackActivePlay(Duration duration) {}
}

Finder get _board => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is ContraptionPainter,
);

ContraptionPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(_board).painter! as ContraptionPainter;

Future<void> _transition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump();
}

Future<void> _runToWin(WidgetTester tester) async {
  await tester.tap(find.text('Let it roll'));
  await tester.pump();
  // Real frame-sized ticks exercise physics; a single long pump is capped by
  // GameScreen and would not actually run the contraption to completion.
  for (var frame = 0; frame < 1250; frame++) {
    await tester.pump(_frame);
    if (find.text('Delightfully delivered!').evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 250));
      return;
    }
    if (find.text('A little adjustment?').evaluate().isNotEmpty) {
      fail(
        'The authored winning arrangement failed in the real UI simulation.',
      );
    }
  }
  fail('The authored arrangement did not finish within 20 simulated seconds.');
}

Future<void> _openBoard(
  WidgetTester tester,
  GameStore store,
  _MonetizationSpy spy, {
  required int index,
  DailyChallenge? daily,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: mayhemTheme(),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GameScreen(
                  initialIndex: index,
                  store: store,
                  monetization: spy,
                  daily: daily != null,
                  dailyChallenge: daily,
                ),
              ),
            ),
            child: const Text('Open test board'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open test board'));
  await _transition(tester);
  expect(find.byType(GameScreen), findsOneWidget);
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final font in {
      'DM Sans': 'DMSans.ttf',
      'Fredoka': 'Fredoka.ttf',
    }.entries) {
      await (FontLoader(
        font.key,
      )..addFont(rootBundle.load('assets/fonts/${font.value}'))).load();
    }
  });

  setUp(() {
    final messenger = binding.defaultBinaryMessenger;
    for (final name in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (_) async => null,
      );
    }
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
        if (call.method == 'create') {
          final id = (call.arguments as Map)['playerId'];
          messenger.setMockMethodCallHandler(
            MethodChannel('xyz.luan/audioplayers/events/$id'),
            (_) async => null,
          );
        }
        return null;
      },
    );
    SharedPreferences.setMockInitialValues({
      'sound': false,
      'music': false,
      'haptics': false,
      'reducedMotion': true,
    });
  });

  Future<(GameStore, _MonetizationSpy)> setup(
    WidgetTester tester, {
    List<GameLevel> dailyCatalog = const [],
    DateTime Function()? clock,
  }) async {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = GameStore(
      await SharedPreferences.getInstance(),
      dailyCatalog: dailyCatalog,
      clock: clock,
    );
    final spy = _MonetizationSpy();
    addTearDown(store.dispose);
    addTearDown(spy.dispose);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
    return (store, spy);
  }

  testWidgets('final campaign Workshop exit never enters the ad hook', (
    tester,
  ) async {
    final (store, spy) = await setup(tester);
    final last = levels.last;
    await store.saveDraft(last, last.solution);
    await _openBoard(tester, store, spy, index: levels.length - 1);
    await _runToWin(tester);
    expect(store.isCompleted(last.id), isTrue);
    expect(spy.completions, ['${last.id}']);
    expect(find.text('Workshop'), findsOneWidget);
    await tester.tap(find.text('Workshop'));
    await _transition(tester);
    expect(find.byType(GameScreen), findsNothing);
    expect(find.text('Open test board'), findsOneWidget);
    expect(spy.nextCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'final contraption remains readable and playable at 200 percent text',
    (tester) async {
      final (store, spy) = await setup(tester);
      tester.view.physicalSize = const Size(320, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final last = levels.last;
      await store.saveDraft(last, last.solution);
      await _openBoard(tester, store, spy, index: levels.length - 1);
      expect(tester.getSize(_board).width, greaterThanOrEqualTo(280));
      await tester.ensureVisible(find.text('Let it roll'));
      await tester.pump();
      await _runToWin(tester);
      expect(find.text('Workshop').hitTestable(), findsOneWidget);
      expect(store.isCompleted(last.id), isTrue);
      await tester.tap(find.text('Workshop'));
      await _transition(tester);
      expect(spy.nextCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('daily uses its own board and keeps its date through midnight', (
    tester,
  ) async {
    // A deterministic, separately identified daily fixture uses real tutorial
    // physics. Its identity must never be replaced by campaign initialIndex 0.
    final dailyLevel = levels.first.copyWith(
      id: 10001,
      title: 'A midnight delivery',
      initialPlacements: levels.first.solution,
    );
    var now = DateTime.utc(2026, 12, 9, 23, 59, 59);
    final (store, spy) = await setup(
      tester,
      dailyCatalog: [dailyLevel],
      clock: () => now,
    );
    final challenge = DailyChallenge(
      date: DateTime.utc(2026, 12, 9),
      dateKey: '2026-12-09',
      level: dailyLevel,
      catalogIndex: 0,
      catalogVersion: 'midnight-fixture-v1',
    );
    await _openBoard(tester, store, spy, index: 0, daily: challenge);
    expect(_painter(tester).level.id, dailyLevel.id);
    expect(find.text(dailyLevel.title), findsOneWidget);
    now = DateTime.utc(2026, 12, 10, 0, 0, 1);
    await _runToWin(tester);
    expect(
      store.completed,
      0,
      reason: 'Daily wins must not complete campaign boards.',
    );
    expect(spy.completions, isEmpty);
    final saved = store.dailyHistory.single;
    expect(saved.dateKey, '2026-12-09');
    expect(saved.levelId, dailyLevel.id);
    expect(saved.catalogVersion, challenge.catalogVersion);
    expect(saved.bestTime, greaterThan(0));
    expect(
      store.dailyComplete,
      isFalse,
      reason: 'The new UTC day is still unplayed.',
    );
    final restored = GameStore(
      store.prefs,
      dailyCatalog: [dailyLevel],
      clock: () => now,
    );
    addTearDown(restored.dispose);
    expect(restored.dailyHistory.single.dateKey, '2026-12-09');
    expect(restored.dailyHistory.single.levelId, dailyLevel.id);
    await tester.tap(find.text('Workshop'));
    await _transition(tester);
    expect(find.byType(GameScreen), findsNothing);
    expect(
      spy.nextCalls,
      0,
      reason: 'Daily exits are never forced-ad opportunities.',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'replaying a saved win never records a new ad-policy completion',
    (tester) async {
      final (store, spy) = await setup(tester);
      await store.recordWin(levels.first, 3, 2);
      await store.saveDraft(levels.first, levels.first.solution);
      await _openBoard(tester, store, spy, index: 0);
      await _runToWin(tester);
      expect(spy.completions, isEmpty);
      await tester.tap(find.text('Next puzzle'));
      await _transition(tester);
      expect(spy.nextCalls, 1);
      expect(spy.nextFirstCompletions, [false]);
      expect(_painter(tester).level.id, levels[1].id);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'collection selection changes the actual biscuit and trail painter',
    (tester) async {
      final (store, spy) = await setup(tester);
      for (final level in levels.take(6)) {
        await store.recordWin(level, 3, 2);
      }
      await tester.pumpWidget(PocketMayhemApp(store: store, monetization: spy));
      await tester.pump();
      await tester.tap(find.byTooltip('Biscuit collection'));
      await _transition(tester);
      await tester.ensureVisible(find.text('Mint swirl'));
      await tester.tap(find.text('Mint swirl'));
      await tester.pump();
      expect(store.selectedCosmetic.id, 'mint');
      await tester.tapAt(const Offset(8, 8));
      await _transition(tester);
      final start = find.text('Continue tinkering');
      await tester.ensureVisible(start);
      await tester.tap(start);
      await _transition(tester);
      final painter = _painter(tester);
      expect(painter.biscuitColor, Color(store.selectedCosmetic.biscuitColor));
      expect(painter.trailColor, Color(store.selectedCosmetic.trailColor));
      expect(painter.biscuitColor, isNotNull);
      final restored = GameStore(store.prefs);
      addTearDown(restored.dispose);
      expect(restored.selectedCosmetic.id, 'mint');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '18 deliveries unlock the next world and its first playable board',
    (tester) async {
      final (store, spy) = await setup(tester);
      final firstNextWorld = levels.firstWhere((level) => level.id == 25);
      for (final level in levels.where((level) => level.id <= 17)) {
        await store.recordWin(level, 1, 3);
      }
      expect(store.isWorldUnlocked(1), isFalse);
      await tester.pumpWidget(PocketMayhemApp(store: store, monetization: spy));
      await tester.pump();
      Finder card(String state) => find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == '${WorldStyle.all[1].name}, $state',
      );
      await tester.scrollUntilVisible(card('locked'), 350);
      await tester.tap(card('locked'));
      await tester.pump();
      final boardTitle = find.text(firstNextWorld.title);
      await tester.scrollUntilVisible(boardTitle, 300);
      await tester.tap(boardTitle);
      await _transition(tester);
      expect(
        find.byType(GameScreen),
        findsNothing,
        reason: 'A locked world must not launch a board.',
      );

      await store.recordWin(levels.firstWhere((level) => level.id == 18), 1, 3);
      await tester.pump();
      expect(store.isWorldUnlocked(1), isTrue);
      expect(store.isUnlocked(levels.indexOf(firstNextWorld)), isTrue);
      await tester.ensureVisible(boardTitle);
      await tester.tap(boardTitle);
      await _transition(tester);
      expect(find.byType(GameScreen), findsOneWidget);
      expect(_painter(tester).level.id, firstNextWorld.id);
      expect(find.text('Let it roll').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'goals modal pauses real simulation and resumes the same attempt',
    (tester) async {
      final (store, spy) = await setup(tester);
      await store.saveDraft(levels.first, levels.first.solution);
      await _openBoard(tester, store, spy, index: 0);
      await tester.tap(find.text('Let it roll'));
      await tester.pump(_frame);
      final simulation = _painter(tester).simulation!;
      await tester.tap(find.byTooltip('Puzzle goals & how to play'));
      await _transition(tester);
      final pausedAt = simulation.elapsed;
      for (var frame = 0; frame < 200; frame++) {
        await tester.pump(_frame);
      }
      expect(find.text('DELIVER'), findsOneWidget);
      expect(simulation.elapsed, pausedAt);
      expect(store.completed, 0);
      await tester.ensureVisible(find.text('Got it'));
      await tester.tap(find.text('Got it'));
      await _transition(tester);
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(_frame);
      }
      expect(identical(_painter(tester).simulation, simulation), isTrue);
      expect(find.text('Got it'), findsNothing);
      expect(find.text('A little breather'), findsNothing);
      expect(simulation.elapsed, greaterThan(pausedAt));
      for (var frame = 0; frame < 375 && !simulation.finished; frame++) {
        await tester.pump(_frame);
      }
      await tester.pump();
      expect(find.text('Delightfully delivered!'), findsOneWidget);
      expect(store.completed, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('closing goals after backgrounding preserves an explicit pause', (
    tester,
  ) async {
    final (store, spy) = await setup(tester);
    await store.saveDraft(levels.first, levels.first.solution);
    await _openBoard(tester, store, spy, index: 0);
    await tester.tap(find.text('Let it roll'));
    await tester.pump(_frame);
    final simulation = _painter(tester).simulation!;
    await tester.tap(find.byTooltip('Puzzle goals & how to play'));
    await _transition(tester);
    final pausedAt = simulation.elapsed;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.ensureVisible(find.text('Got it'));
    await tester.tap(find.text('Got it'));
    await _transition(tester);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(_frame);
    }
    expect(find.text('A little breather'), findsOneWidget);
    expect(simulation.elapsed, pausedAt);
    await tester.tap(find.text('Keep tinkering'));
    await tester.pump();
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(_frame);
    }
    expect(simulation.elapsed, greaterThan(pausedAt));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'returning from background before dismissing goals stays paused',
    (tester) async {
      final (store, spy) = await setup(tester);
      await store.saveDraft(levels.first, levels.first.solution);
      await _openBoard(tester, store, spy, index: 0);
      await tester.tap(find.text('Let it roll'));
      await tester.pump(_frame);
      final simulation = _painter(tester).simulation!;
      await tester.tap(find.byTooltip('Puzzle goals & how to play'));
      await _transition(tester);
      final pausedAt = simulation.elapsed;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.ensureVisible(find.text('Got it'));
      await tester.tap(find.text('Got it'));
      await _transition(tester);
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(_frame);
      }
      expect(find.text('A little breather'), findsOneWidget);
      expect(simulation.elapsed, pausedAt);
      expect(tester.takeException(), isNull);
    },
  );
}
