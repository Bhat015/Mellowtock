import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tidy_tuck/main.dart';
import 'package:tidy_tuck/services/app_services.dart';
import 'package:tidy_tuck/services/catalog.dart';
import 'package:tidy_tuck/services/game_feel.dart';
import 'package:tidy_tuck/services/monetization/monetization_controller.dart';
import 'package:tidy_tuck/services/progress.dart';

import 'fonts.dart';

Future<AppServices> services({Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = Progress(await SharedPreferences.getInstance());
  return AppServices(
    progress: p,
    feel: GameFeel(p),
    catalog: await Catalog.load(rootBundle),
    monetization: MonetizationController(adsEnabled: false, billingEnabled: false, rewardedEnabled: false),
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('home shows the first box, the daily card and the rooms', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 892));
    final s = await tester.runAsync(() => services());
    await tester.pumpWidget(TidyTuckApp(services: s!));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Your first box'), findsOneWidget);
    expect(find.text('Daily Tuck'), findsOneWidget);
    expect(find.text('Kitchen Drawer'), findsOneWidget);
    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the first box teaches, then plays with accessible items', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 892));
    final s = await tester.runAsync(() => services());
    await tester.pumpWidget(TidyTuckApp(services: s!));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Start tidying'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Drag and turn'), findsOneWidget);
    expect(find.bySemanticsLabel("Let's tidy"), findsOneWidget);
    await tester.tap(find.text("Let's tidy"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel(RegExp(r'^Cookie, in the tray')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Peeler, in the tray')), findsNWidgets(2));
    expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    // Tap to turn an item: it stays in the tray.
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Spatula')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel(RegExp(r'^Spatula, in the tray')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('settings lists comfort options and hides purchases without billing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 892));
    final s = await tester.runAsync(() => services());
    await tester.pumpWidget(TidyTuckApp(services: s!));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Tap to place'), findsOneWidget);
    expect(find.text('Reduced motion'), findsOneWidget);
    expect(find.text('Remove ads'), findsNothing);
    expect(find.text('Restore purchases'), findsNothing);
    await tester.tap(find.text('Tap to place'));
    await tester.pump();
    expect(s.progress.tapToPlace, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
