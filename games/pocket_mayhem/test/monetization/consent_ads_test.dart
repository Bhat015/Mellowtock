import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pocket_mayhem/services/monetization/ad_policy.dart';
import 'package:pocket_mayhem/services/monetization/ad_privacy.dart';
import 'package:pocket_mayhem/services/monetization/audience.dart';
import 'package:pocket_mayhem/services/monetization/monetization_config.dart';
import 'package:pocket_mayhem/services/monetization/monetization_controller.dart';
import 'package:pocket_mayhem/services/monetization/purchase_store.dart';
import 'package:pocket_mayhem/services/monetization/purchase_verifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _ageKey = 'pocket_mayhem.audience.age_band.v1';
const _policyKey = 'pocket_mayhem.monetization.policy.v1';
const _allowed = ConsentSnapshot(
  requiresForm: false,
  canRequestAds: true,
  privacyOptionsRequired: true,
);
const _required = ConsentSnapshot(
  requiresForm: true,
  canRequestAds: false,
  privacyOptionsRequired: true,
);
const _denied = ConsentSnapshot(
  requiresForm: false,
  canRequestAds: false,
  privacyOptionsRequired: true,
);

class _Dialog implements PrivacyDialog {
  final dismissed = Completer<void>();
  int shown = 0;
  bool disposed = false;
  @override
  Future<void> show() {
    shown++;
    return dismissed.future;
  }

  @override
  void dispose() => disposed = true;
}

class _Consent implements ConsentGateway {
  ConsentSnapshot state = _allowed;
  Completer<void>? updateWait;
  Completer<PrivacyDialog>? loadWait;
  Completer<void>? optionsWait;
  bool updateFails = false;
  bool optionsFail = false;
  final requestedBands = <AudienceAgeBand>[];
  int get updates => requestedBands.length;
  int loads = 0;
  int options = 0;
  final dialog = _Dialog();
  @override
  Future<void> update(AudienceAgeBand ageBand) async {
    requestedBands.add(ageBand);
    if (updateFails) throw StateError('Offline');
    await updateWait?.future;
  }

  @override
  Future<ConsentSnapshot> snapshot() async => state;
  @override
  Future<PrivacyDialog> loadForm() async {
    loads++;
    return loadWait == null ? dialog : await loadWait!.future;
  }

  @override
  Future<void> showPrivacyOptions() async {
    options++;
    if (optionsFail) throw StateError('Form unavailable');
    await optionsWait?.future;
  }
}

class _Ad implements FullscreenAd {
  int shows = 0;
  bool disposed = false;
  bool failShow = false;
  bool hangMethod = false;
  void Function()? onShown;
  void Function()? onDismissed;
  @override
  Future<void> show({
    required void Function() onShown,
    required void Function() onDismissed,
    required void Function() onFailed,
  }) {
    shows++;
    this.onShown = onShown;
    this.onDismissed = onDismissed;
    if (failShow) {
      onFailed();
      return Future.value();
    }
    return hangMethod ? Completer<void>().future : Future.value();
  }

  @override
  void dispose() => disposed = true;
}

class _Ads implements AdsGateway {
  int initializations = 0;
  bool initializeFails = false;
  Completer<void>? initializeWait;
  final loads = <Completer<FullscreenAd>>[];
  @override
  Future<void> initialize() async {
    initializations++;
    if (initializeFails) throw StateError('SDK unavailable');
    await initializeWait?.future;
  }

  @override
  Future<FullscreenAd> load(String unitId) {
    final result = Completer<FullscreenAd>();
    loads.add(result);
    return result.future;
  }
}

class _Store implements PurchaseStore {
  final events = StreamController<List<PurchaseDetails>>.broadcast(sync: true);
  List<PurchaseDetails> owned = [];
  Future<ProductDetailsResponse> Function()? productQuery;
  @override
  Stream<List<PurchaseDetails>> get purchases => events.stream;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<ProductDetailsResponse> queryProducts(Set<String> ids) async =>
      productQuery != null
      ? await productQuery!()
      : ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'remove_ads',
              title: 'Remove Ads',
              description: 'Test fixture',
              price: '₹149',
              rawPrice: 149,
              currencyCode: 'INR',
            ),
          ],
          notFoundIDs: [],
        );
  @override
  Future<void> restore() async => events.add(owned);
  @override
  Future<bool> buy(ProductDetails product) async => true;
  @override
  Future<void> complete(PurchaseDetails purchase) async {}
}

class _Verifier implements PurchaseVerifier {
  final result = Completer<PurchaseVerification>();
  @override
  Future<PurchaseVerification> verify(PurchaseDetails purchase) =>
      result.future;
}

PurchaseDetails _purchase(PurchaseStatus status) => PurchaseDetails(
  productID: 'remove_ads',
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: 'synthetic-test-token',
    source: 'google_play',
  ),
  transactionDate: null,
  status: status,
);

class _FailingPrefs implements SharedPreferences {
  _FailingPrefs(this.delegate);
  final SharedPreferences delegate;
  bool fail = true;
  @override
  Object? get(String key) => delegate.get(key);
  @override
  String? getString(String key) => delegate.getString(key);
  @override
  Future<bool> setString(String key, String value) async =>
      key == _ageKey && fail ? false : delegate.setString(key, value);
  @override
  Future<bool> remove(String key) async => delegate.remove(key);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _flush() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void _seed({Object? age = 'under_13', bool eligible = true}) {
  final policy = AdPolicy();
  if (eligible) {
    policy.trackActivePlay(const Duration(minutes: 11));
    for (var i = 0; i < 12; i++) {
      policy.recordLevelCompletion('$i');
    }
  }
  SharedPreferences.setMockInitialValues({
    _ageKey: ?age,
    _policyKey: jsonEncode(policy.toJson()),
  });
}

MonetizationController _create(
  _Consent consent,
  _Ads ads, {
  Duration timeout = const Duration(seconds: 2),
  SharedPreferences? prefs,
}) => MonetizationController(
  consent: consent,
  ads: ads,
  adsEnabled: true,
  billingEnabled: false,
  serviceTimeout: timeout,
  preferences: prefs,
);

Future<void> _start(MonetizationController controller) async {
  await controller.initialize();
  await controller.platformServicesReady;
  await _flush();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reconnection closes ad gate while product availability is pending',
    () async {
      _seed();
      final store = _Store()
        ..productQuery = () async => ProductDetailsResponse(
          productDetails: [],
          notFoundIDs: ['remove_ads'],
        );
      final ads = _Ads();
      final c = MonetizationController(
        store: store,
        verifier: _Verifier(),
        productId: 'remove_ads',
        billingEnabled: true,
        consent: _Consent(),
        ads: ads,
        adsEnabled: true,
      );
      await _start(c);
      final ad = _Ad();
      ads.loads.single.complete(ad);
      await _flush();
      expect(c.ownershipUnresolved, isFalse);
      final pending = Completer<ProductDetailsResponse>();
      store.productQuery = () => pending.future;
      final restore = c.restorePurchases();
      await c.beforeNextLevel(firstCompletion: true);
      expect(c.ownershipUnresolved, isTrue);
      expect(ad.disposed, isTrue);
      expect(ad.shows, 0);
      pending.complete(
        ProductDetailsResponse(productDetails: [], notFoundIDs: ['remove_ads']),
      );
      await restore;
      expect(c.ownershipUnresolved, isFalse);
      c.dispose();
      await store.events.close();
    },
  );

  test(
    'purchase receipt closes the ad gate before server verification',
    () async {
      _seed();
      final store = _Store();
      final verifier = _Verifier();
      final ads = _Ads();
      final c = MonetizationController(
        store: store,
        verifier: verifier,
        productId: 'remove_ads',
        billingEnabled: true,
        consent: _Consent(),
        ads: ads,
        adsEnabled: true,
      );
      await _start(c);
      final ad = _Ad();
      ads.loads.single.complete(ad);
      await _flush();
      store.events.add([_purchase(PurchaseStatus.purchased)]);
      // No event-loop yield: Next must be safe even before verification starts.
      await c.beforeNextLevel(firstCompletion: true);
      expect(ad.disposed, isTrue);
      expect(ad.shows, 0);
      expect(c.ownershipUnresolved, isTrue);
      expect(c.adsRemoved, isFalse);
      verifier.result.complete(
        const PurchaseVerification(VerificationStatus.valid),
      );
      await _flush();
      expect(c.adsRemoved, isTrue);
      expect(c.ownershipUnresolved, isFalse);
      c.trackActivePlay(const Duration(seconds: 1));
      await c.beforeNextLevel(firstCompletion: true);
      expect(ads.loads, hasLength(1));
      expect(ad.shows, 0);
      c.dispose();
      await store.events.close();
    },
  );

  test(
    'startup restoration suppresses ads while unresolved and after ownership',
    () async {
      _seed();
      final store = _Store()..owned = [_purchase(PurchaseStatus.restored)];
      final verifier = _Verifier();
      final consent = _Consent();
      final ads = _Ads();
      final c = MonetizationController(
        store: store,
        verifier: verifier,
        productId: 'remove_ads',
        billingEnabled: true,
        consent: consent,
        ads: ads,
        adsEnabled: true,
      );
      await c.initialize();
      await _flush();
      await c.beforeNextLevel(firstCompletion: true);
      expect(c.ownershipUnresolved, isTrue);
      expect(ads.loads, isEmpty);
      verifier.result.complete(
        const PurchaseVerification(VerificationStatus.valid),
      );
      await c.platformServicesReady;
      await _flush();
      expect(c.adsRemoved, isTrue);
      expect(consent.updates, 0);
      expect(ads.initializations, 0);
      expect(ads.loads, isEmpty);
      c.dispose();
      await store.events.close();
    },
  );

  test(
    'UMP age flag follows the local choice and ad targeting stays child-directed',
    () {
      for (final band in AudienceAgeBand.values) {
        expect(
          familyConsentParameters(band).tagForUnderAgeOfConsent,
          band != AudienceAgeBand.adult,
          reason: band.label,
        );
      }
      final ads = familyAdConfiguration();
      expect(ads.ageRestrictedTreatment, AgeRestrictedTreatment.child);
      expect(ads.maxAdContentRating, MaxAdContentRating.g);
      expect(
        MonetizationConfig.supportsAudience('children_and_families'),
        isTrue,
      );
      for (final audience in [
        '',
        'adult',
        'unknown',
        'CHILDREN_AND_FAMILIES',
      ]) {
        expect(MonetizationConfig.supportsAudience(audience), isFalse);
      }
    },
  );

  for (final unknown in <Object?>[null, 'adult_default', 18, true]) {
    test(
      'missing or invalid age $unknown never starts consent or ads',
      () async {
        _seed(age: unknown);
        final consent = _Consent();
        final ads = _Ads();
        final c = _create(consent, ads);
        await _start(c);
        expect(c.needsAgeChoice, isTrue);
        c.setConsentSurface(ConsentSurface.home);
        await c.beforeNextLevel(firstCompletion: true);
        expect(consent.updates, 0);
        expect(ads.initializations, 0);
        expect(ads.loads, isEmpty);
        c.dispose();
      },
    );
  }

  test(
    'every age band persists and forgetting it invalidates cached ads',
    () async {
      _seed(age: null);
      final consent = _Consent();
      final ads = _Ads();
      final c = _create(consent, ads);
      await _start(c);
      for (final band in AudienceAgeBand.values) {
        await c.setAgeBand(band);
        await _flush();
        expect(c.ageBand, band);
        expect(consent.requestedBands.last, band);
        expect(
          (await SharedPreferences.getInstance()).getString(_ageKey),
          band.storageValue,
        );
      }
      final ad = _Ad();
      ads.loads.last.complete(ad);
      await _flush();
      await c.setAgeBand(null);
      expect(ad.disposed, isTrue);
      expect(c.needsAgeChoice, isTrue);
      expect(
        (await SharedPreferences.getInstance()).containsKey(_ageKey),
        isFalse,
      );
      c.dispose();
      // Clean up stale fake native loads just as a late SDK callback would arrive.
      for (final load in ads.loads.where((load) => !load.isCompleted)) {
        load.complete(_Ad());
      }
      final reopened = _create(_Consent(), _Ads());
      await _start(reopened);
      expect(reopened.ageBand, isNull);
      reopened.dispose();
    },
  );

  test('changing age discards an adult form before it can open', () async {
    _seed(age: AudienceAgeBand.adult.storageValue);
    final consent = _Consent()..state = _required;
    final ads = _Ads();
    final c = _create(consent, ads);
    await _start(c);
    expect(c.privacyOptionsRequired, isTrue);
    expect(consent.dialog.shown, 0);
    consent.state = const ConsentSnapshot(
      requiresForm: false,
      canRequestAds: false,
      privacyOptionsRequired: false,
    );
    await c.setAgeBand(AudienceAgeBand.under13);
    c.setConsentSurface(ConsentSurface.home);
    await _flush();
    expect(consent.requestedBands, [
      AudienceAgeBand.adult,
      AudienceAgeBand.under13,
    ]);
    expect(consent.dialog.disposed, isTrue);
    expect(consent.dialog.shown, 0);
    expect(c.privacyOptionsRequired, isFalse);
    expect(ads.initializations, 0);
    c.dispose();
  });

  test(
    'saved coarse band restores; no other personal information is stored',
    () async {
      _seed(age: null, eligible: false);
      final c = _create(_Consent(), _Ads());
      await _start(c);
      await c.setAgeBand(AudienceAgeBand.age13To15);
      await _flush();
      c.dispose();
      final reopened = _create(_Consent(), _Ads());
      await _start(reopened);
      expect(reopened.ageBand, AudienceAgeBand.age13To15);
      final keys = (await SharedPreferences.getInstance()).getKeys();
      expect(keys.where((key) => key.contains('audience')), [_ageKey]);
      reopened.dispose();
    },
  );

  test('age write failure is contained and can be retried', () async {
    _seed(age: null, eligible: false);
    final prefs = _FailingPrefs(await SharedPreferences.getInstance());
    final c = _create(_Consent(), _Ads(), prefs: prefs);
    await _start(c);
    await c.setAgeBand(AudienceAgeBand.under13);
    expect(c.statusMessage, contains('could not be saved'));
    expect(prefs.delegate.getString(_ageKey), isNull);
    prefs.fail = false;
    await c.setAgeBand(AudienceAgeBand.under13);
    expect(prefs.delegate.getString(_ageKey), 'under_13');
    c.dispose();
  });

  test(
    'slow consent update cannot open a form after entering gameplay',
    () async {
      _seed();
      final consent = _Consent()
        ..state = _required
        ..updateWait = Completer<void>();
      final ads = _Ads();
      final c = _create(consent, ads);
      c.setConsentSurface(ConsentSurface.home);
      await c.initialize();
      await _flush();
      c.setConsentSurface(ConsentSurface.hidden);
      consent.updateWait!.complete();
      await c.platformServicesReady;
      expect(consent.dialog.shown, 0);
      expect(ads.initializations, 0);
      c.setConsentSurface(ConsentSurface.settings);
      expect(consent.dialog.shown, 0);
      c.setConsentSurface(ConsentSurface.home);
      expect(consent.dialog.shown, 1);
      expect(c.consentUiBusy, isTrue);
      consent.state = _allowed;
      consent.dialog.dismissed.complete();
      await _flush();
      expect(c.consentUiBusy, isFalse);
      expect(ads.initializations, 1);
      c.dispose();
      ads.loads.single.complete(_Ad());
    },
  );

  test(
    'slow form load waits while backgrounded and for a safe home route',
    () async {
      _seed();
      final consent = _Consent()
        ..state = _required
        ..loadWait = Completer<PrivacyDialog>();
      final ads = _Ads();
      final c = _create(consent, ads);
      c.setConsentSurface(ConsentSurface.home);
      await c.initialize();
      await _flush();
      c.didChangeAppLifecycleState(AppLifecycleState.paused);
      consent.loadWait!.complete(consent.dialog);
      await c.platformServicesReady;
      expect(consent.dialog.shown, 0);
      c.setConsentSurface(ConsentSurface.hidden);
      c.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(consent.dialog.shown, 0);
      c.setConsentSurface(ConsentSurface.home);
      expect(consent.dialog.shown, 1);
      c.dispose();
      await _flush();
      expect(consent.dialog.disposed, isTrue);
      expect(ads.initializations, 0);
    },
  );

  test('timed-out form load is disposed if it eventually completes', () async {
    _seed();
    final consent = _Consent()
      ..state = _required
      ..loadWait = Completer<PrivacyDialog>();
    final ads = _Ads();
    final c = _create(consent, ads, timeout: const Duration(milliseconds: 10));
    c.setConsentSurface(ConsentSurface.home);
    await _start(c);
    consent.loadWait!.complete(consent.dialog);
    await _flush();
    expect(consent.dialog.shown, 0);
    expect(consent.dialog.disposed, isTrue);
    expect(c.consentUiBusy, isFalse);
    expect(ads.initializations, 0);
    c.dispose();
  });

  test(
    'late update after disposal cannot initialize ads or show a form',
    () async {
      _seed();
      final consent = _Consent()
        ..state = _required
        ..updateWait = Completer<void>();
      final ads = _Ads();
      final c = _create(consent, ads);
      c.setConsentSurface(ConsentSurface.home);
      await c.initialize();
      await _flush();
      c.dispose();
      consent.updateWait!.complete();
      await c.platformServicesReady;
      expect(consent.loads, 0);
      expect(ads.initializations, 0);
    },
  );

  test(
    'privacy changes invalidate earlier loads even if new choices allow ads',
    () async {
      _seed();
      final consent = _Consent();
      final ads = _Ads();
      final c = _create(consent, ads);
      await _start(c);
      final oldLoad = ads.loads.single;
      c.setConsentSurface(ConsentSurface.settings);
      consent.optionsWait = Completer<void>();
      final editing = c.showPrivacyOptions();
      await c.showPrivacyOptions();
      expect(consent.options, 1);
      consent.optionsWait!.complete();
      await editing;
      await _flush();
      expect(ads.loads, hasLength(2));
      final stale = _Ad();
      oldLoad.complete(stale);
      await _flush();
      expect(stale.disposed, isTrue);
      final fresh = _Ad();
      ads.loads.last.complete(fresh);
      await _flush();
      final next = c.beforeNextLevel(firstCompletion: true);
      await _flush();
      expect(fresh.shows, 1);
      expect(stale.shows, 0);
      fresh.onDismissed!();
      await next;
      c.dispose();
    },
  );

  test(
    'privacy refusal or error closes the ad gate and disposes the loaded ad',
    () async {
      for (final failure in [false, true]) {
        _seed();
        final consent = _Consent();
        final ads = _Ads();
        final c = _create(consent, ads);
        await _start(c);
        final ad = _Ad();
        ads.loads.single.complete(ad);
        await _flush();
        c.setConsentSurface(ConsentSurface.settings);
        consent.state = _denied;
        consent.optionsFail = failure;
        await c.showPrivacyOptions();
        expect(ad.disposed, isTrue);
        expect(c.consentUiBusy, isFalse);
        await c.beforeNextLevel(firstCompletion: true);
        expect(ad.shows, 0);
        expect(ads.loads, hasLength(1));
        c.dispose();
      }
    },
  );

  test('privacy UI cannot be opened from gameplay or the background', () async {
    _seed();
    final consent = _Consent();
    final ads = _Ads();
    final c = _create(consent, ads);
    await _start(c);
    await c.showPrivacyOptions();
    expect(consent.options, 0);
    c.setConsentSurface(ConsentSurface.settings);
    c.didChangeAppLifecycleState(AppLifecycleState.paused);
    await c.showPrivacyOptions();
    expect(consent.options, 0);
    c.dispose();
    ads.loads.single.complete(_Ad());
  });

  test(
    'backgrounding discards in-flight loads without accepting stale resume callbacks',
    () async {
      _seed();
      final ads = _Ads();
      final c = _create(_Consent(), ads);
      await _start(c);
      final old = ads.loads.single;
      c.didChangeAppLifecycleState(AppLifecycleState.inactive);
      c.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _flush();
      expect(ads.loads, hasLength(2));
      final stale = _Ad();
      old.complete(stale);
      await _flush();
      expect(stale.disposed, isTrue);
      final fresh = _Ad();
      ads.loads.last.complete(fresh);
      await _flush();
      c.dispose();
      expect(fresh.disposed, isTrue);
    },
  );

  test(
    'missing ad never holds Next or restarts an in-flight request',
    () async {
      _seed();
      final ads = _Ads();
      final c = _create(_Consent(), ads);
      await _start(c);
      await c.beforeNextLevel(firstCompletion: true);
      await c.beforeNextLevel(firstCompletion: true);
      expect(ads.loads, hasLength(1));
      c.dispose();
      ads.loads.single.complete(_Ad());
    },
  );

  test(
    'ad presentation is single-use and duplicate shown callbacks spend one allowance',
    () async {
      _seed();
      final ads = _Ads();
      final c = _create(_Consent(), ads);
      await _start(c);
      final ad = _Ad();
      ads.loads.single.complete(ad);
      await _flush();
      final next = c.beforeNextLevel(firstCompletion: true);
      await _flush();
      await c.beforeNextLevel(firstCompletion: true);
      expect(ad.shows, 1);
      ad.onShown!();
      ad.onShown!();
      ad.onDismissed!();
      ad.onDismissed!();
      await next;
      await _flush();
      final saved = jsonDecode(
        (await SharedPreferences.getInstance()).getString(_policyKey)!,
      );
      expect(saved['sessionImpressions'], 1);
      expect(saved['newWinsSinceAd'], 0);
      expect(ad.disposed, isTrue);
      c.dispose();
    },
  );

  test(
    'failed ad display releases Next without consuming an impression',
    () async {
      _seed();
      final ads = _Ads();
      final c = _create(_Consent(), ads);
      await _start(c);
      final ad = _Ad()..failShow = true;
      ads.loads.single.complete(ad);
      await _flush();
      await c.beforeNextLevel(firstCompletion: true);
      await _flush();
      final saved = jsonDecode(
        (await SharedPreferences.getInstance()).getString(_policyKey)!,
      );
      expect(saved['sessionImpressions'], 0);
      expect(ad.disposed, isTrue);
      c.dispose();
    },
  );

  test('dispose releases Next even if native show never returns', () async {
    _seed();
    final ads = _Ads();
    final c = _create(_Consent(), ads);
    await _start(c);
    final ad = _Ad()..hangMethod = true;
    ads.loads.single.complete(ad);
    await _flush();
    final next = c.beforeNextLevel(firstCompletion: true);
    await _flush();
    c.dispose();
    await next;
    expect(ad.disposed, isTrue);
    ad.onShown!();
    ad.onDismissed!(); // Late callbacks are inert.
  });

  test(
    'timed-out ad loads are disposed and do not become showable later',
    () async {
      _seed();
      final ads = _Ads();
      final c = _create(
        _Consent(),
        ads,
        timeout: const Duration(milliseconds: 10),
      );
      await _start(c);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final ad = _Ad();
      ads.loads.single.complete(ad);
      await _flush();
      expect(ad.disposed, isTrue);
      await c.beforeNextLevel(firstCompletion: true);
      expect(ad.shows, 0);
      expect(ads.loads, hasLength(1));
      c.dispose();
    },
  );

  test(
    'consent network failure suppresses ads and retries only on a later resume',
    () async {
      _seed();
      final consent = _Consent()..updateFails = true;
      final ads = _Ads();
      final c = _create(consent, ads);
      await _start(c);
      expect(consent.updates, 1);
      expect(ads.initializations, 0);
      consent.updateFails = false;
      c.didChangeAppLifecycleState(AppLifecycleState.paused);
      c.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _flush();
      expect(consent.updates, 2);
      expect(ads.initializations, 1);
      c.dispose();
      ads.loads.single.complete(_Ad());
    },
  );

  test(
    'SDK initialization failure never opens ad gate or breaks gameplay',
    () async {
      _seed();
      final ads = _Ads()..initializeFails = true;
      final c = _create(_Consent(), ads);
      await _start(c);
      await c.beforeNextLevel(firstCompletion: true);
      expect(ads.loads, isEmpty);
      expect(c.consentUiBusy, isFalse);
      c.dispose();
    },
  );

  test(
    'first experience does not preload ads before ten active minutes',
    () async {
      _seed(eligible: false);
      final ads = _Ads();
      final c = _create(_Consent(), ads);
      await _start(c);
      expect(ads.loads, isEmpty);
      for (var i = 0; i < 12; i++) {
        c.recordLevelCompletion('$i');
      }
      c.trackActivePlay(
        const Duration(minutes: 11),
      ); // Suspended frame ignored.
      await c.beforeNextLevel(firstCompletion: true);
      expect(ads.loads, isEmpty);
      c.dispose();
    },
  );
  test(
    'privacy options gateway waits for native dismissal and propagates errors',
    () async {
      const channel = 'plugins.flutter.io/google_mobile_ads/ump';
      const codec = StandardMethodCodec();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final dismissed = Completer<void>();
      messenger.setMockMessageHandler(channel, (message) async {
        expect(
          codec.decodeMethodCall(message).method,
          'UserMessagingPlatform#showPrivacyOptionsForm',
        );
        await dismissed.future;
        return codec.encodeSuccessEnvelope(null);
      });
      addTearDown(() => messenger.setMockMessageHandler(channel, null));
      var complete = false;
      final showing = GoogleConsentGateway().showPrivacyOptions().then(
        (_) => complete = true,
      );
      await _flush();
      expect(complete, isFalse);
      dismissed.complete();
      await showing;
      expect(complete, isTrue);
      messenger.setMockMessageHandler(
        channel,
        (_) async =>
            codec.encodeErrorEnvelope(code: '3', message: 'Form unavailable'),
      );
      await expectLater(
        GoogleConsentGateway().showPrivacyOptions(),
        throwsA(isA<FormError>()),
      );
    },
  );

  test(
    'dispose releases privacy-options wait and late errors stay inert',
    () async {
      _seed();
      final consent = _Consent()..optionsWait = Completer<void>();
      final ads = _Ads();
      final c = _create(consent, ads);
      await _start(c);
      c.setConsentSurface(ConsentSurface.settings);
      final editing = c.showPrivacyOptions();
      await _flush();
      expect(c.consentUiBusy, isTrue);
      c.dispose();
      await editing;
      consent.optionsWait!.completeError(StateError('Late native failure'));
      ads.loads.single.complete(_Ad());
      await _flush();
      expect(ads.initializations, 1);
    },
  );

  test(
    'consent form dismissal error leaves ads suppressed and frees UI',
    () async {
      _seed();
      final consent = _Consent()..state = _required;
      final ads = _Ads();
      final c = _create(consent, ads);
      c.setConsentSurface(ConsentSurface.home);
      await _start(c);
      consent.dialog.dismissed.completeError(
        StateError('Native dismissal failure'),
      );
      await _flush();
      expect(c.consentUiBusy, isFalse);
      expect(consent.dialog.disposed, isTrue);
      expect(ads.initializations, 0);
      c.dispose();
    },
  );

  test(
    'forgetting age during consent update prevents late SDK initialization',
    () async {
      _seed();
      final consent = _Consent()..updateWait = Completer<void>();
      final ads = _Ads();
      final c = _create(consent, ads);
      await c.initialize();
      await _flush();
      await c.setAgeBand(null);
      consent.updateWait!.complete();
      await c.platformServicesReady;
      await _flush();
      expect(c.needsAgeChoice, isTrue);
      expect(ads.initializations, 0);
      expect(consent.loads, 0);
      c.dispose();
    },
  );

  test(
    'background initialization waits for a later foreground resume',
    () async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      _seed();
      final consent = _Consent();
      final ads = _Ads();
      final c = _create(consent, ads);
      await _start(c);
      expect(consent.updates, 0);
      expect(ads.initializations, 0);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _flush();
      expect(consent.updates, 1);
      expect(ads.initializations, 1);
      c.dispose();
      ads.loads.single.complete(_Ad());
    },
  );
}
