import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/services/monetization/ad_privacy.dart';
import 'package:pocket_mayhem/services/monetization/audience.dart';

import '../../tools/qa/ad_probe.dart';

class _Consent implements ConsentGateway {
  bool allow = false;
  bool required = false;
  bool fail = false;
  @override
  Future<void> update(AudienceAgeBand ageBand) async {
    expect(ageBand, AudienceAgeBand.under13);
    if (fail) throw StateError('Offline');
  }

  @override
  Future<ConsentSnapshot> snapshot() async => ConsentSnapshot(
    requiresForm: required,
    canRequestAds: allow,
    privacyOptionsRequired: false,
  );
  @override
  Future<PrivacyDialog> loadForm() => throw UnimplementedError();
  @override
  Future<void> showPrivacyOptions() => throw UnimplementedError();
}

class _Ad implements FullscreenAd {
  bool disposed = false;
  @override
  void dispose() => disposed = true;
  @override
  Future<void> show({
    required void Function() onShown,
    required void Function() onDismissed,
    required void Function() onFailed,
  }) async => onShown();
}

class _Ads implements AdsGateway {
  int initialized = 0;
  final loaded = Completer<FullscreenAd>();
  @override
  Future<void> initialize() async => initialized++;
  @override
  Future<FullscreenAd> load(String unitId) {
    expect(unitId, 'ca-app-pub-3940256099942544/1033173712');
    return loaded.future;
  }
}

Finder _button(String text) => find.widgetWithText(FilledButton, text);
bool _enabled(WidgetTester tester, String text) =>
    tester.widget<FilledButton>(_button(text)).onPressed != null;
Future<void> _check(WidgetTester tester) async {
  await tester.tap(_button('Check child UMP status'));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets(
    'probe load requires successful UMP permission, not just a completed check',
    (tester) async {
      final consent = _Consent();
      final ads = _Ads();
      await tester.pumpWidget(
        MaterialApp(
          home: AdProbe(ads: ads, consent: consent),
        ),
      );
      expect(_enabled(tester, 'Load official test ad'), isFalse);
      await _check(tester);
      expect(_enabled(tester, 'Load official test ad'), isFalse);
      consent.allow = true;
      consent.required = true;
      await _check(tester);
      expect(_enabled(tester, 'Load official test ad'), isFalse);
      consent.required = false;
      await _check(tester);
      expect(_enabled(tester, 'Load official test ad'), isTrue);
      consent.fail = true;
      await _check(tester);
      expect(_enabled(tester, 'Load official test ad'), isFalse);
      expect(ads.initialized, 0);
    },
  );

  testWidgets('probe timeout releases controls and discards a late native ad', (
    tester,
  ) async {
    final consent = _Consent()..allow = true;
    final ads = _Ads();
    await tester.pumpWidget(
      MaterialApp(
        home: AdProbe(
          ads: ads,
          consent: consent,
          serviceTimeout: const Duration(milliseconds: 20),
        ),
      ),
    );
    await _check(tester);
    await tester.tap(_button('Load official test ad'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.text('Test load failed: TimeoutException'), findsOneWidget);
    expect(_enabled(tester, 'Check child UMP status'), isTrue);
    final stale = _Ad();
    ads.loaded.complete(stale);
    await tester.pump();
    expect(stale.disposed, isTrue);
    expect(_enabled(tester, 'Show official test ad'), isFalse);
  });

  testWidgets(
    'probe background invalidates loads and requires a new UMP check',
    (tester) async {
      final consent = _Consent()..allow = true;
      final ads = _Ads();
      await tester.pumpWidget(
        MaterialApp(
          home: AdProbe(ads: ads, consent: consent),
        ),
      );
      await _check(tester);
      await tester.tap(_button('Load official test ad'));
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      final stale = _Ad();
      ads.loaded.complete(stale);
      await tester.pump();
      expect(stale.disposed, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(_enabled(tester, 'Load official test ad'), isFalse);
      expect(_enabled(tester, 'Check child UMP status'), isTrue);
    },
  );

  testWidgets('probe disposal releases an already showing native ad', (
    tester,
  ) async {
    final consent = _Consent()..allow = true;
    final ads = _Ads();
    await tester.pumpWidget(
      MaterialApp(
        home: AdProbe(ads: ads, consent: consent),
      ),
    );
    await _check(tester);
    await tester.tap(_button('Load official test ad'));
    await tester.pump();
    final ad = _Ad();
    ads.loaded.complete(ad);
    await tester.pump();
    await tester.tap(_button('Show official test ad'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(ad.disposed, isTrue);
  });
}
