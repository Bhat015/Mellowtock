import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/services/monetization/monetization_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'ordinary build offers no fake purchase or ownership and never shows ads',
    () async {
      SharedPreferences.setMockInitialValues({});
      final controller = MonetizationController();
      await controller.initialize();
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
