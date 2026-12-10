import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:pocket_mayhem/services/monetization/purchase_store.dart';

class _Manager implements BillingClientManager {
  @override
  Stream<PurchasesResultWrapper> get purchasesUpdatedStream =>
      const Stream.empty();
  @override
  Stream<UserChoiceDetailsWrapper> get userChoiceDetailsStream =>
      const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Android extends InAppPurchaseAndroidPlatform {
  _Android(this.response) : super(manager: _Manager());
  final BillingResponse response;
  int calls = 0;
  @override
  Future<BillingResultWrapper> completePurchase(
    PurchaseDetails purchase,
  ) async {
    calls++;
    return BillingResultWrapper(
      responseCode: response,
      debugMessage: 'synthetic-private-token',
    );
  }
}

class _OtherStore extends InAppPurchasePlatform {
  int calls = 0;
  @override
  Future<void> completePurchase(PurchaseDetails purchase) async => calls++;
}

PurchaseDetails purchase() => PurchaseDetails(
  productID: 'remove_ads',
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: 'synthetic-private-token',
    source: 'google_play',
  ),
  transactionDate: null,
  status: PurchaseStatus.purchased,
)..pendingCompletePurchase = true;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Android non-OK completion stays pending and exposes no native debug text',
    () async {
      for (final code in [
        BillingResponse.error,
        BillingResponse.serviceUnavailable,
        BillingResponse.itemNotOwned,
      ]) {
        final platform = _Android(code);
        final store = PlatformPurchaseStore(completionPlatform: platform);
        final item = purchase();
        await expectLater(
          store.complete(item),
          throwsA(isA<PurchaseCompletionException>()),
        );
        expect(item.pendingCompletePurchase, isTrue);
        expect(platform.calls, 1);
        expect(
          const PurchaseCompletionException().toString(),
          isNot(contains('synthetic-private-token')),
        );
      }
    },
  );

  test(
    'Android successful completion clears only the transaction pending flag',
    () async {
      final platform = _Android(BillingResponse.ok);
      final item = purchase();
      await PlatformPurchaseStore(completionPlatform: platform).complete(item);
      expect(item.pendingCompletePurchase, isFalse);
      expect(platform.calls, 1);
    },
  );

  test(
    'other platforms still finish through their normal platform API',
    () async {
      final platform = _OtherStore();
      final item = purchase();
      await PlatformPurchaseStore(completionPlatform: platform).complete(item);
      expect(item.pendingCompletePurchase, isFalse);
      expect(platform.calls, 1);
    },
  );
}
