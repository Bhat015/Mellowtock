import 'package:in_app_purchase/in_app_purchase.dart';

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
  Future<void> complete(PurchaseDetails purchase) =>
      InAppPurchase.instance.completePurchase(purchase);
}
