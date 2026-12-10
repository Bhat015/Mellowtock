import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';
import 'package:pocket_mayhem/services/game_store.dart';
import 'package:pocket_mayhem/services/monetization/monetization_controller.dart';
import 'package:pocket_mayhem/ui/contraption_painter.dart';
import 'package:pocket_mayhem/ui/game_screen.dart';
import 'package:pocket_mayhem/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final level = levels[10];
  final board = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is ContraptionPainter,
  );

  setUpAll(() async {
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

  Future<GameStore> launch(WidgetTester tester, Size viewport) async {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = GameStore(await SharedPreferences.getInstance());
    // Do not initialize: drag tests must never contact an ad or store SDK.
    final monetization = MonetizationController();
    addTearDown(store.dispose);
    addTearDown(monetization.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: mayhemTheme(),
        home: GameScreen(
          initialIndex: 10,
          store: store,
          monetization: monetization,
        ),
      ),
    );
    await tester.pump();
    expect(board, findsOneWidget);
    expect(tester.takeException(), isNull);
    return store;
  }

  ContraptionPainter painter(WidgetTester tester) =>
      tester.widget<CustomPaint>(board).painter! as ContraptionPainter;

  Map<String, (int, int)> layout(List<Placement> placements) => {
    for (final p in placements) p.gadgetId: (p.socketIndex, p.rotationIndex),
  };

  Offset socket(WidgetTester tester, int index) {
    final bounds = tester.getRect(board);
    final point = level.sockets[index];
    return bounds.topLeft +
        Offset(
          point.x / boardWidth * bounds.width,
          point.y / boardHeight * bounds.height,
        );
  }

  Future<TestGesture> startDrag(WidgetTester tester, int socketIndex) async {
    final gesture = await tester.startGesture(socket(tester, socketIndex));
    // Cross touch slop in two ordinary pointer samples before traveling.
    await gesture.moveBy(const Offset(10, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(10, 0));
    await tester.pump(const Duration(milliseconds: 16));
    expect(painter(tester).dragPosition, isNotNull);
    return gesture;
  }

  Future<void> close(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  testWidgets('a fast drag selects the piece where the finger first touched', (
    tester,
  ) async {
    await launch(tester, const Size(320, 640));
    final before = layout(painter(tester).placements);
    final gesture = await tester.startGesture(socket(tester, 0));
    await gesture.moveTo(socket(tester, 3));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
    await tester.pump();
    expect(layout(painter(tester).placements), {
      ...before,
      'ramp': (3, before['ramp']!.$2),
    });
    await close(tester);
  });

  for (final viewport in [const Size(390, 844), const Size(320, 640)]) {
    final name = '${viewport.width.toInt()}px';

    testWidgets(
      '$name: dragging to an empty socket commits and saves on release',
      (tester) async {
        final store = await launch(tester, viewport);
        final before = layout(painter(tester).placements);
        final gesture = await startDrag(tester, 0);
        await gesture.moveTo(socket(tester, 3));
        await tester.pump(const Duration(milliseconds: 16));
        expect(painter(tester).selectedId, 'ramp');
        expect(
          layout(painter(tester).placements),
          before,
          reason: 'The preview must not commit before the finger is released.',
        );
        expect(
          painter(tester).dragPosition!.x,
          closeTo(level.sockets[3].x, .01),
        );
        await gesture.up();
        await tester.pump();
        final expected = {...before, 'ramp': (3, before['ramp']!.$2)};
        expect(layout(painter(tester).placements), expected);
        expect(painter(tester).dragPosition, isNull);
        expect(layout(store.draft(level)), expected);
        await close(tester);
      },
    );

    testWidgets('$name: dropping on an occupied socket swaps both gadgets', (
      tester,
    ) async {
      final store = await launch(tester, viewport);
      final before = layout(painter(tester).placements);
      final gesture = await startDrag(tester, 1);
      await gesture.moveTo(socket(tester, 2));
      await tester.pump(const Duration(milliseconds: 16));
      expect(painter(tester).selectedId, 'spring');
      await gesture.up();
      await tester.pump();
      final expected = {
        ...before,
        'spring': (2, before['spring']!.$2),
        'fan': (1, before['fan']!.$2),
      };
      expect(layout(painter(tester).placements), expected);
      expect(layout(store.draft(level)), expected);
      expect(painter(tester).dragPosition, isNull);
      expect(
        () => level.resolveParts(painter(tester).placements),
        returnsNormally,
      );
      await close(tester);
    });

    testWidgets('$name: canceling a live drag keeps the original layout', (
      tester,
    ) async {
      final store = await launch(tester, viewport);
      final before = layout(painter(tester).placements);
      final gesture = await startDrag(tester, 1);
      await gesture.moveTo(socket(tester, 3));
      await tester.pump(const Duration(milliseconds: 16));
      expect(painter(tester).dragPosition, isNotNull);
      await gesture.cancel();
      await tester.pump();
      expect(painter(tester).dragPosition, isNull);
      expect(layout(painter(tester).placements), before);
      expect(layout(store.draft(level)), before);
      expect(store.prefs.containsKey('draft.${level.id}'), isFalse);
      await close(tester);
    });
  }
}
