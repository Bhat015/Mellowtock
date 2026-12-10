import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/services/game_store.dart';
import 'package:pocket_mayhem/services/monetization/audience.dart';
import 'package:pocket_mayhem/services/monetization/monetization_controller.dart';
import 'package:pocket_mayhem/ui/game_screen.dart';
import 'package:pocket_mayhem/ui/home_screen.dart';
import 'package:pocket_mayhem/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Only platform monetization is replaced. Navigation, dialogs, text input,
// local game preferences, and the game widgets are real.
class _FamilyServices extends MonetizationController {
  _FamilyServices({this.withAds = true, this.withBilling = true});
  final bool withAds;
  final bool withBilling;
  ConsentSurface surface = ConsentSurface.hidden;
  AudienceAgeBand? chosenBand;
  bool busy = false;
  int purchases = 0;
  int restores = 0;
  final choices = <AudienceAgeBand?>[];

  @override
  bool get ageChoiceReady => true;
  @override
  bool get needsAgeChoice => chosenBand == null;
  @override
  AudienceAgeBand? get ageBand => chosenBand;
  @override
  bool get consentUiBusy => busy;
  @override
  bool get adsConfigured => withAds;
  @override
  bool get billingConfigured => withBilling;
  @override
  bool get privacyOptionsRequired => true;
  @override
  bool get purchaseAvailable => withBilling && !busy;
  @override
  String get priceLabel => '₹99';
  @override
  void setConsentSurface(ConsentSurface value) => surface = value;
  @override
  Future<void> setAgeBand(AudienceAgeBand? value) async {
    choices.add(value);
    chosenBand = value;
    notifyListeners();
  }

  @override
  Future<void> buyRemoveAds() async => purchases++;
  @override
  Future<void> restorePurchases() async => restores++;

  void setBusy(bool value) {
    busy = value;
    notifyListeners();
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find.byType(Scrollable).last;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
    }
  }
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _answerGate(WidgetTester tester) async {
  final question = tester
      .widget<Text>(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data?.startsWith('What is ') ?? false),
        ),
      )
      .data!;
  final numbers = RegExp(
    r'\d+',
  ).allMatches(question).map((match) => int.parse(match.group(0)!)).toList();
  await tester.enterText(find.byType(TextField), '${numbers[0] * numbers[1]}');
  await _tap(tester, find.text('Continue'));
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
    SharedPreferences.setMockInitialValues({
      'sound': false,
      'music': false,
      'haptics': false,
      'reducedMotion': true,
    });
    final messenger = binding.defaultBinaryMessenger;
    for (final channel in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(channel),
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
  });

  Future<_FamilyServices> launch(
    WidgetTester tester, {
    double scale = 1,
    bool ads = true,
    bool billing = true,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = GameStore(await SharedPreferences.getInstance());
    final services = _FamilyServices(withAds: ads, withBilling: billing);
    addTearDown(store.dispose);
    addTearDown(services.dispose);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: mayhemTheme(),
        home: HomeScreen(store: store, monetization: services),
      ),
    );
    await _settle(tester);
    return services;
  }

  for (final mode in [
    (name: 'ad-free', ads: false, billing: false),
    (name: 'ad-test', ads: true, billing: false),
    (name: 'billing-test', ads: false, billing: true),
  ]) {
    testWidgets('${mode.name} exposes only its configured services', (
      tester,
    ) async {
      final services = await launch(
        tester,
        ads: mode.ads,
        billing: mode.billing,
      );
      if (mode.ads) {
        await _tap(tester, find.text('Choose age group'));
        expect(find.text('Under 13'), findsOneWidget);
        await _tap(
          tester,
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Not now'),
          ),
        );
      } else {
        await tester.scrollUntilVisible(
          find.text('Six places to get carried away'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        expect(find.text('Choose age group'), findsNothing);
      }
      await _tap(tester, find.byTooltip('Settings'));
      expect(find.text('Age group'), mode.ads ? findsOneWidget : findsNothing);
      expect(
        find.text('Privacy choices'),
        mode.ads ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Restore purchases'),
        mode.billing ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Remove ads · ₹99'),
        mode.billing ? findsOneWidget : findsNothing,
      );
      for (final label in ['Privacy policy', 'Terms', 'Support']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(services.purchases, 0);
      expect(services.restores, 0);
      expect(services.choices, mode.ads ? [null] : isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'unknown age never blocks play and consent stays off game routes',
    (tester) async {
      final services = await launch(tester);
      expect(services.surface, ConsentSurface.home);
      await _tap(tester, find.text('Let’s make a little mayhem'));
      expect(find.byType(GameScreen), findsOneWidget);
      expect(services.surface, ConsentSurface.hidden);
      expect(services.choices, isEmpty);
      await _tap(tester, find.byTooltip('Back to workshop'));
      expect(services.surface, ConsentSurface.home);
      await _tap(tester, find.text('Not now'));
      expect(services.ageBand, isNull);
      expect(services.choices, isEmpty);
      expect(find.text('Who is playing?'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'neutral age dialog has no preselection and settings can forget choice',
    (tester) async {
      final services = await launch(tester, scale: 2);
      await _tap(tester, find.text('Choose age group'));
      expect(services.surface, ConsentSurface.hidden);
      for (final band in AudienceAgeBand.values) {
        expect(find.text(band.label), findsOneWidget);
      }
      expect(find.byType(RadioListTile<AudienceAgeBand>), findsNothing);
      expect(services.choices, isEmpty);
      await _tap(tester, find.text('Under 13'));
      expect(services.choices, [AudienceAgeBand.under13]);
      expect(services.surface, ConsentSurface.home);
      await _tap(tester, find.byTooltip('Settings'));
      expect(services.surface, ConsentSurface.settings);
      await _tap(tester, find.text('Age group'));
      expect(services.surface, ConsentSurface.hidden);
      await _tap(tester, find.text('Not now'));
      expect(services.choices, [AudienceAgeBand.under13, null]);
      expect(services.surface, ConsentSurface.settings);
      expect(find.text('Not chosen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('wrong and cancelled grown-up checks never purchase or restore', (
    tester,
  ) async {
    final services = await launch(tester);
    await _tap(tester, find.byTooltip('Settings'));
    await _tap(tester, find.text('Remove ads · ₹99'));
    expect(services.surface, ConsentSurface.hidden);
    await tester.enterText(find.byType(TextField), '1');
    await _tap(tester, find.text('Continue'));
    expect(find.text('Please try again.'), findsOneWidget);
    expect(services.purchases, 0);
    await _tap(tester, find.text('Back to play'));
    expect(services.surface, ConsentSurface.settings);
    await _tap(tester, find.text('Restore purchases'));
    await _tap(tester, find.text('Back to play'));
    expect(services.restores, 0);
    await _tap(tester, find.text('Remove ads · ₹99'));
    await _answerGate(tester);
    expect(services.purchases, 1);
    expect(services.surface, ConsentSurface.settings);
    await _tap(tester, find.text('Restore purchases'));
    await _answerGate(tester);
    expect(services.restores, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'policies open directly while Support requires the grown-up check',
    (tester) async {
      final launched = <String>[];
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          if (call.method == 'launch') {
            launched.add((call.arguments as Map)['url'] as String);
          }
          return true;
        },
      );
      addTearDown(
        () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          null,
        ),
      );
      await launch(tester);
      await _tap(tester, find.byTooltip('Settings'));
      await _tap(tester, find.text('Privacy policy'));
      expect(find.text('For grown-ups'), findsNothing);
      expect(launched, ['https://mellowtock.web.app/privacy']);
      await _tap(tester, find.text('Terms'));
      expect(find.text('For grown-ups'), findsNothing);
      expect(launched, [
        'https://mellowtock.web.app/privacy',
        'https://mellowtock.web.app/terms',
      ]);
      launched.clear();
      await _tap(tester, find.text('Support'));
      expect(find.text('For grown-ups'), findsOneWidget);
      expect(launched, isEmpty);
      await _tap(tester, find.text('Back to play'));
      expect(launched, isEmpty);
      await _tap(tester, find.text('Support'));
      await _answerGate(tester);
      expect(launched, ['https://mellowtock.web.app/support']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('grown-up check fits enlarged text with the keyboard open', (
    tester,
  ) async {
    final services = await launch(tester, scale: 2);
    await _tap(tester, find.byTooltip('Settings'));
    await _tap(tester, find.text('Restore purchases'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    addTearDown(tester.view.resetViewInsets);
    await _settle(tester);
    await _answerGate(tester);
    expect(services.restores, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'consent overlay blocks navigation and background never advertises home',
    (tester) async {
      final services = await launch(tester);
      services.setBusy(true);
      await tester.pump();
      await _tap(tester, find.text('Let’s make a little mayhem'));
      expect(find.byType(GameScreen), findsNothing);
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pump();
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.tune_rounded),
            )
            .onPressed,
        isNull,
      );
      services.setBusy(false);
      await tester.pump();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(services.surface, ConsentSurface.hidden);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      expect(services.surface, ConsentSurface.home);
      expect(tester.takeException(), isNull);
    },
  );
}
