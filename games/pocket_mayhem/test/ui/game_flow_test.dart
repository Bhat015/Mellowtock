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
import 'package:shared_preferences/shared_preferences.dart';

const _frame = Duration(milliseconds: 16);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Layout assertions should use the shipped glyph metrics, not the test
    // binding's square Ahem fallback, especially for narrow, enlarged labels.
    for (final font in {
      'DM Sans': 'DMSans.ttf',
      'Fredoka': 'Fredoka.ttf',
    }.entries) {
      final loader = FontLoader(font.key)
        ..addFont(rootBundle.load('assets/fonts/${font.value}'));
      await loader.load();
    }
  });

  setUp(() {
    // Sound is disabled in preferences, but AudioPlayer still creates/disposes
    // its native handle. Stub only that boundary; real game physics runs below.
    final messenger = binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global/events'),
      (_) async => null,
    );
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

  Future<(GameStore, MonetizationController)> launchHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = GameStore(await SharedPreferences.getInstance());
    final monetization = MonetizationController();
    addTearDown(store.dispose);
    addTearDown(monetization.dispose);
    await tester.pumpWidget(
      PocketMayhemApp(store: store, monetization: monetization),
    );
    await tester.pump();
    expect(
      tester.takeException(),
      isNull,
      reason: 'Home must fit the viewport.',
    );
    return (store, monetization);
  }

  Future<void> openContinue(WidgetTester tester, {bool fresh = true}) async {
    final start = find.text(
      fresh ? 'Let’s make a little mayhem' : 'Continue tinkering',
    );
    await tester.ensureVisible(start);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    await tester.tap(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text('Let it roll'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  Future<void> runUntilResult(WidgetTester tester) async {
    // The real ticker caps its step; one six-second pump would only advance
    // 50 ms. Use real frame-sized deltas and stop at the visible result.
    for (var frame = 0; frame < 375; frame++) {
      await tester.pump(_frame);
      if (find.text('Delightfully delivered!').evaluate().isNotEmpty ||
          find.text('A little adjustment?').evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 250));
        return;
      }
    }
    fail('The opening puzzle did not reach a result within six seconds.');
  }

  for (final config in [
    (name: 'small phone', size: const Size(320, 640), scale: 1.0),
    (name: 'normal phone', size: const Size(390, 844), scale: 1.0),
    (name: 'large text', size: const Size(390, 844), scale: 1.5),
    (
      name: 'small phone with large text',
      size: const Size(320, 640),
      scale: 1.5,
    ),
    (
      name: 'small phone with 200 percent text',
      size: const Size(320, 640),
      scale: 2.0,
    ),
  ]) {
    testWidgets('${config.name}: home, tutorial win, next, and back fit', (
      tester,
    ) async {
      final (store, _) = await launchHome(
        tester,
        size: config.size,
        textScale: config.scale,
      );
      if (config.name == 'normal phone') {
        // Cover the default animated mode as well as reduced-motion layouts.
        await store.setOption('reducedMotion', false);
        await tester.pump();
      }
      await openContinue(tester);
      expect(
        find.descendant(
          of: find.byType(GameScreen),
          matching: find.text(levels.first.title),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Let it roll'));
      await tester.pump();
      await tester.tap(find.text('Let it roll'));
      await tester.pump();
      await runUntilResult(tester);
      expect(find.text('Delightfully delivered!'), findsOneWidget);
      expect(store.stars[levels.first.id], 3);
      expect(store.isUnlocked(1), isTrue);
      expect(tester.takeException(), isNull, reason: 'Result must fit.');

      await tester.tap(find.text('Next puzzle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(GameScreen),
          matching: find.text(levels[1].title),
        ),
        findsOneWidget,
      );
      expect(find.text('Let it roll'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Back to workshop'));
      await tester.pump();
      await tester.tap(find.byTooltip('Back to workshop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(find.byType(GameScreen), findsNothing);
      expect(find.text('Continue tinkering'), findsOneWidget);
      expect(
        tester.takeException(),
        isNull,
        reason: 'Back navigation must fit.',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }

  testWidgets(
    'failed attempt keeps edits, and rotate/undo produces a real win',
    (tester) async {
      final (store, _) = await launchHome(tester);
      await store.recordWin(levels.first, 3, 2);
      await tester.pump();
      await openContinue(tester, fresh: false);
      expect(
        find.descendant(
          of: find.byType(GameScreen),
          matching: find.text(levels[1].title),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Let it roll'));
      await tester.pump();
      await runUntilResult(tester);
      expect(find.text('A little adjustment?'), findsOneWidget);
      expect(store.completed, 1);

      await tester.tap(find.text('Tweak & try again'));
      await tester.pump();
      expect(find.text('Spot 1'), findsOneWidget);
      expect(find.text('37°'), findsOneWidget);
      await tester.tap(find.byTooltip('Rotate left'));
      await tester.pump();
      expect(find.text('0°'), findsOneWidget);
      await tester.tap(find.byTooltip('Rotate left'));
      await tester.pump();
      expect(find.text('-37°'), findsOneWidget);
      await tester.tap(find.byTooltip('Undo last change'));
      await tester.pump();
      expect(find.text('0°'), findsOneWidget);
      await tester.tap(find.byTooltip('Rotate left'));
      await tester.pump();
      expect(store.draft(levels[1]).single.rotationIndex, 0);

      await tester.tap(find.text('Let it roll'));
      await tester.pump();
      await runUntilResult(tester);
      expect(find.text('Delightfully delivered!'), findsOneWidget);
      expect(store.completed, 2);
      expect(store.prefs.containsKey('draft.${levels[1].id}'), isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets('move and undo persist the arrangement across navigation', (
    tester,
  ) async {
    final (store, _) = await launchHome(tester);
    await openContinue(tester);
    await tester.tap(find.text('Spot 1'));
    await tester.pump();
    expect(find.text('Spot 2'), findsOneWidget);
    await tester.tap(find.text('Spot 2'));
    await tester.pump();
    expect(find.text('Spot 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo last change'));
    await tester.pump();
    expect(find.text('Spot 2'), findsOneWidget);
    expect(store.draft(levels.first).single.socketIndex, 1);
    await tester.tap(find.byTooltip('Back to workshop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    await openContinue(tester);
    expect(find.text('Spot 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('pause stops simulation and resume completes the same attempt', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final (store, _) = await launchHome(tester);
      await openContinue(tester);
      await tester.tap(find.text('Let it roll'));
      await tester.pump(_frame);
      expect(find.semantics.byLabel('Back to tinkering'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      for (var frame = 0; frame < 200; frame++) {
        await tester.pump(_frame);
      }
      expect(find.text('A little breather'), findsOneWidget);
      expect(find.semantics.byLabel('Keep tinkering'), findsOneWidget);
      expect(find.semantics.byLabel('Back to tinkering'), findsNothing);
      expect(store.completed, 0);
      expect(find.text('Delightfully delivered!'), findsNothing);
      await tester.tap(find.text('Keep tinkering'));
      await tester.pump();
      await runUntilResult(tester);
      expect(find.text('Delightfully delivered!'), findsOneWidget);
      expect(store.completed, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('board keeps its size and position through launch and result', (
    tester,
  ) async {
    final (store, _) = await launchHome(tester);
    await store.setOption('reducedMotion', false);
    await tester.pump();
    await openContinue(tester);
    final board = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is ContraptionPainter,
    );
    final planningBounds = tester.getRect(board);
    await tester.tap(find.text('Let it roll'));
    await tester.pump();
    for (var frame = 0; frame < 32; frame++) {
      await tester.pump(_frame);
    }
    expect(find.text('A little idea in motion…'), findsOneWidget);
    expect(
      tester.getRect(board),
      planningBounds,
      reason: 'Shrinking controls must not zoom or shift the machine.',
    );
    await runUntilResult(tester);
    expect(find.text('Delightfully delivered!'), findsOneWidget);
    expect(
      tester.getRect(board),
      planningBounds,
      reason: 'Showing the result must preserve the finished machine.',
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('settings remains scrollable at large text on a small phone', (
    tester,
  ) async {
    final (store, _) = await launchHome(
      tester,
      size: const Size(320, 640),
      textScale: 1.5,
    );
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(find.text('Make yourself comfortable'), findsOneWidget);
    await tester.ensureVisible(find.text('Gentle motion'));
    await tester.tap(find.text('Gentle motion'));
    await tester.pump();
    expect(store.reducedMotion, isFalse);
    await tester.ensureVisible(find.text('Support'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Support').hitTestable(), findsOneWidget);
    expect(find.text('Restore purchases'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
    'every authored board has usable controls on a small phone at large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = GameStore(await SharedPreferences.getInstance());
      final monetization = MonetizationController();
      addTearDown(store.dispose);
      addTearDown(monetization.dispose);
      for (var index = 0; index < levels.length; index++) {
        await tester.pumpWidget(
          MaterialApp(
            theme: mayhemTheme(),
            home: GameScreen(
              key: ValueKey(levels[index].id),
              initialIndex: index,
              store: store,
              monetization: monetization,
            ),
          ),
        );
        await tester.pump();
        expect(
          find.text('Let it roll').hitTestable(),
          findsOneWidget,
          reason: 'Level ${levels[index].id} launch must remain reachable.',
        );
        expect(find.byTooltip('Rotate right').hitTestable(), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason:
              'Level ${levels[index].id} must fit with ${levels[index].gadgets.length} gadgets.',
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
