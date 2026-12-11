import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tidy_tuck/game/game.dart';
import 'package:tidy_tuck/services/app_services.dart';
import 'package:tidy_tuck/services/catalog.dart';
import 'package:tidy_tuck/services/game_feel.dart';
import 'package:tidy_tuck/services/monetization/monetization_controller.dart';
import 'package:tidy_tuck/services/progress.dart';
import 'package:tidy_tuck/ui/home_screen.dart';
import 'package:tidy_tuck/ui/puzzle/piece_view.dart';
import 'package:tidy_tuck/ui/puzzle/puzzle_screen.dart';
import 'package:tidy_tuck/ui/puzzle/teach.dart';
import 'package:tidy_tuck/ui/settings_screen.dart';
import 'package:tidy_tuck/ui/theme.dart';

import '../support/controlled_preferences.dart';
import 'fonts.dart';

const quietSettings = <String, Object>{
  'tidy_tuck.sound': false,
  'tidy_tuck.music': false,
  'tidy_tuck.haptics': false,
  'tidy_tuck.teach': <String>['turn'],
};

Future<AppServices> services(ControlledPreferences prefs) async {
  final progress = Progress(prefs);
  return AppServices(
    progress: progress,
    feel: GameFeel(progress),
    catalog: await Catalog.load(rootBundle),
    monetization: MonetizationController(adsEnabled: false, billingEnabled: false, rewardedEnabled: false),
  );
}

Widget app(Widget child, {double scale = 1.3}) => MaterialApp(
  theme: tidyTheme(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: child,
);

Future<void> close(WidgetTester tester, AppServices services) async {
  await tester.pumpWidget(const SizedBox());
  await services.progress.flush();
  services.monetization.dispose();
  services.feel.dispose();
  services.progress.dispose();
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  testWidgets('Privacy and Terms open directly; support still requires the grown-up check', (tester) async {
    await binding.setSurfaceSize(const Size(390, 844));
    final launched = <String>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') launched.add((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    final s = (await tester.runAsync(() => services(ControlledPreferences(quietSettings))))!;
    await tester.pumpWidget(app(SettingsScreen(services: s)));
    for (final title in ['Privacy policy', 'Terms']) {
      await tester.ensureVisible(find.text(title));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text(title));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('For grown-ups'), findsNothing);
    }
    expect(launched, [Links.privacy.toString(), Links.terms.toString()]);
    await tester.ensureVisible(find.text('Help and feedback'));
    await tester.tap(find.text('Help and feedback'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('For grown-ups'), findsOneWidget);
    expect(launched, hasLength(2));
    expect(tester.takeException(), isNull);
    await close(tester, s);
  });

  for (final reducedMotion in [true, false]) {
    testWidgets('first-box teaching ghost respects reduced motion $reducedMotion', (tester) async {
      await binding.setSurfaceSize(const Size(390, 844));
      final prefs = ControlledPreferences({...quietSettings, 'tidy_tuck.reduced_motion': reducedMotion});
      final s = (await tester.runAsync(() => services(prefs)))!;
      await tester.pumpWidget(app(PuzzleScreen(services: s, level: s.catalog.box(0, 1))));
      await tester.pump(const Duration(milliseconds: 500));
      final coach = find.byWidgetPredicate((widget) => widget.runtimeType.toString() == '_Coach');
      final art = find.descendant(of: coach, matching: find.byType(PieceArt));
      expect(art, findsOneWidget);
      final before = tester.getRect(art);
      await tester.pump(const Duration(milliseconds: 650));
      final after = tester.getRect(art);
      if (reducedMotion) {
        expect(after, before, reason: 'The explanatory ghost stays still when motion is reduced.');
      } else {
        expect((after.center - before.center).distance, greaterThan(20));
      }
      expect(tester.takeException(), isNull);
      await close(tester, s);
    });
  }

  testWidgets('all room rule cards fit a narrow phone and their dismissal remains reachable', (tester) async {
    await binding.setSurfaceSize(const Size(320, 568));
    const keys = ['turn', 'fixed', 'upright', 'shapes', 'pairs', 'zones', 'mix', 'finale'];
    for (final scale in [1.3, 2.0]) {
      for (final room in rooms) {
        await tester.pumpWidget(
          app(
            Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showTeachCard(context, key: keys[room.index], room: room, reducedMotion: true),
                  child: const Text('Open'),
                ),
              ),
            ),
            scale: scale,
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '${room.name} at text scale $scale');
        await tester.ensureVisible(find.text("Let's tidy"));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text("Let's tidy"));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(Dialog), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  for (final screen in ['home', 'puzzle', 'settings']) {
    testWidgets('$screen exposes failed progress saves and retries until durable', (tester) async {
      await binding.setSurfaceSize(const Size(320, 568));
      final prefs = ControlledPreferences(quietSettings)..rejectWrites = true;
      final s = (await tester.runAsync(() => services(prefs)))!;
      s.progress.recordTucked(s.catalog.box(0, 1), usedHint: false);
      await s.progress.flush();
      expect(s.progress.saveFailed, isTrue);
      final page = switch (screen) {
        'home' => HomeScreen(services: s),
        'puzzle' => PuzzleScreen(services: s, level: s.catalog.box(0, 2)),
        _ => SettingsScreen(services: s),
      };
      await tester.pumpWidget(app(page));
      await tester.pump(const Duration(milliseconds: 400));
      if (screen == 'puzzle') {
        await tester.tap(find.byTooltip('Progress not saved. Open save options'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(find.text('Progress not saved on this device'), findsOneWidget);
      expect(Progress(prefs).isTucked('kitchen-01'), isFalse);
      final pause = Completer<void>();
      prefs
        ..rejectWrites = false
        ..pauseWrites = pause;
      await tester.ensureVisible(find.text('Retry saving'));
      await tester.tap(find.text('Retry saving'));
      await tester.pump();
      expect(find.text('Progress not saved on this device'), findsOneWidget);
      expect(find.text('Saving…'), findsOneWidget);
      expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Saving…')).onPressed, isNull);
      pause.complete();
      await s.progress.flush();
      await tester.pump();
      expect(find.text('Progress not saved on this device'), findsNothing);
      expect(Progress(prefs).isTucked('kitchen-01'), isTrue);
      if (screen == 'puzzle') expect(find.text('Progress saved on this device.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester, s);
    });
  }

  testWidgets('save failure never shrinks large puzzle boards or pushes tray pieces into controls', (tester) async {
    await binding.setSurfaceSize(const Size(320, 568));
    final catalog = (await tester.runAsync(() => Catalog.load(rootBundle)))!;
    for (final level in catalog.levels.where((level) => level.number == 20)) {
      final prefs = ControlledPreferences({...quietSettings, 'tidy_tuck.reduced_motion': true});
      final progress = Progress(prefs);
      final s = AppServices(
        progress: progress,
        feel: GameFeel(progress),
        catalog: catalog,
        monetization: MonetizationController(adsEnabled: false, billingEnabled: false, rewardedEnabled: false),
      );
      await tester.pumpWidget(app(PuzzleScreen(services: s, level: level)));
      await tester.pump(const Duration(milliseconds: 500));
      final firstPiece = find.byType(PieceView).evaluate().first;
      final before = firstPiece.findAncestorRenderObjectOfType<RenderStack>()!.size;
      prefs.rejectWrites = true;
      progress.setSetting('sound', false);
      await progress.flush();
      await tester.pump();
      expect(find.byTooltip('Progress not saved. Open save options'), findsOneWidget);
      for (final element in find.byType(PieceView).evaluate()) {
        final piece = element.widget as PieceView;
        final shape = orientationsOf(piece.kind)[piece.turns % 4];
        final playArea = element.findAncestorRenderObjectOfType<RenderStack>()!.size;
        expect(playArea, before, reason: '${level.id} must retain its play area when storage fails');
        final footprint = Rect.fromCenter(center: piece.center, width: piece.cell * shape.width, height: piece.cell * shape.height);
        final bounds = (Offset.zero & playArea).inflate(.01);
        expect(
          bounds.contains(footprint.topLeft) && bounds.contains(footprint.bottomRight),
          isTrue,
          reason: '${level.id} ${piece.key} must remain inside the interactive play area',
        );
      }
      expect(tester.takeException(), isNull);
      await close(tester, s);
    }
  });
}
