import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/services/monetization/monetization_controller.dart';
import 'package:pocket_mayhem/services/monetization/ad_privacy.dart';
import 'package:pocket_mayhem/services/monetization/audience.dart';
import 'package:pocket_mayhem/services/monetization/purchase_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _UnusedAds implements AdsGateway {
  int calls = 0;
  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls++;
    throw StateError('Ad-free build reached the ads gateway.');
  }
}

class _UnusedConsent implements ConsentGateway {
  int calls = 0;
  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls++;
    throw StateError('Ad-free build reached the consent gateway.');
  }
}

class _UnusedStore implements PurchaseStore {
  int calls = 0;
  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls++;
    throw StateError('Ad-free build reached the store gateway.');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'ordinary build offers no fake purchase or ownership and never shows ads',
    () async {
      SharedPreferences.setMockInitialValues({});
      final ads = _UnusedAds();
      final consent = _UnusedConsent();
      final store = _UnusedStore();
      final controller = MonetizationController(
        ads: ads,
        consent: consent,
        store: store,
      );
      await controller.initialize();
      await controller.platformServicesReady;
      expect(controller.adsConfigured, isFalse);
      expect(controller.billingConfigured, isFalse);
      // Even a saved/changed age choice and an otherwise eligible play history
      // must not start the future monetized release's SDK paths.
      await controller.setAgeBand(AudienceAgeBand.adult);
      controller.setConsentSurface(ConsentSurface.home);
      controller.trackActivePlay(const Duration(minutes: 60));
      expect(controller.purchaseAvailable, isFalse);
      expect(controller.adsRemoved, isFalse);
      expect(controller.priceLabel, isNull);
      expect(controller.privacyOptionsRequired, isFalse);
      await controller.buyRemoveAds();
      expect(controller.adsRemoved, isFalse);
      await controller.restorePurchases();
      expect(controller.adsRemoved, isFalse);
      expect(controller.statusMessage, contains('not available'));
      for (var index = 0; index < 15; index++) {
        final first = controller.recordLevelCompletion('$index');
        await controller.beforeNextLevel(firstCompletion: first);
      }
      await Future<void>.delayed(Duration.zero);
      expect(ads.calls, 0);
      expect(consent.calls, 0);
      expect(store.calls, 0);
      controller.dispose();
    },
  );

  test('level completion uniqueness persists across app restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final first = MonetizationController();
    await first.initialize();
    expect(first.recordLevelCompletion('kitchen-1'), isTrue);
    first.dispose();
    await Future<void>.delayed(Duration.zero);
    final reopened = MonetizationController();
    await reopened.initialize();
    expect(reopened.recordLevelCompletion('kitchen-1'), isFalse);
    reopened.dispose();
  });
}
