import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';

/// Platform boundary so delayed store events and failures can be tested.
abstract interface class PurchaseStore {
  Stream<List<PurchaseDetails>> get purchases;
  Future<bool> isAvailable();
  Future<ProductDetailsResponse> queryProducts(Set<String> ids);
  Future<void> restore();
  Future<bool> buy(ProductDetails product);
  Future<void> complete(PurchaseDetails purchase);
}

class PlatformPurchaseStore implements PurchaseStore {
  PlatformPurchaseStore({
    @visibleForTesting InAppPurchasePlatform? completionPlatform,
  }) : _completionPlatform = completionPlatform;

  final InAppPurchasePlatform? _completionPlatform;

  @override
  Stream<List<PurchaseDetails>> get purchases =>
      InAppPurchase.instance.purchaseStream;

  @override
  Future<bool> isAvailable() => InAppPurchase.instance.isAvailable();

  @override
  Future<ProductDetailsResponse> queryProducts(Set<String> ids) =>
      InAppPurchase.instance.queryProductDetails(ids);

  @override
  Future<void> restore() => InAppPurchase.instance.restorePurchases();

  @override
  Future<bool> buy(ProductDetails product) => InAppPurchase.instance
      .buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));

  @override
  Future<void> complete(PurchaseDetails purchase) async {
    // The purchase stream/isAvailable initializes the native plugin before any
    // transaction is delivered. The public facade erases Android's result code
    // to Future<void>; a completed Future is not proof of acknowledgement.
    final platform = _completionPlatform ?? InAppPurchasePlatform.instance;
    if (platform is InAppPurchaseAndroidPlatform) {
      final result = await platform.completePurchase(purchase);
      if (result.responseCode != BillingResponse.ok) {
        throw const PurchaseCompletionException();
      }
    } else {
      await platform.completePurchase(purchase);
    }
    purchase.pendingCompletePurchase = false;
  }
}

/// Do not expose native debug messages, which may contain purchase evidence.
class PurchaseCompletionException implements Exception {
  const PurchaseCompletionException();

  @override
  String toString() => 'Purchase completion requires retry.';
}
