import 'package:in_app_purchase/in_app_purchase.dart';

/// Cached store evidence is never a cached entitlement. Only a fresh server
/// verification can grant ownership in a new app process.
class PurchaseEvidence {
  const PurchaseEvidence({
    required this.productId,
    required this.source,
    required this.serverData,
    this.purchaseId,
  });

  final String productId;
  final String source;
  final String serverData;
  final String? purchaseId;

  factory PurchaseEvidence.fromPurchase(PurchaseDetails purchase) =>
      PurchaseEvidence(
        productId: purchase.productID,
        source: purchase.verificationData.source,
        serverData: purchase.verificationData.serverVerificationData,
        purchaseId: purchase.purchaseID,
      );

  static PurchaseEvidence? fromJson(
    Map<String, dynamic> json, {
    required String expectedProductId,
  }) {
    final data = json['serverData'];
    final source = json['source'];
    final purchaseId = json['purchaseId'];
    if (json['version'] != 1 ||
        json['productId'] != expectedProductId ||
        data is! String ||
        data.isEmpty ||
        data.length > 262144 ||
        source is! String ||
        !{'google_play', 'app_store'}.contains(source) ||
        (purchaseId != null &&
            (purchaseId is! String || purchaseId.length > 256)) ||
        (source == 'google_play' &&
            (data.length > 4096 ||
                RegExp(r'[\s\x00-\x1f\x7f]').hasMatch(data)))) {
      return null;
    }
    return PurchaseEvidence(
      productId: expectedProductId,
      source: source,
      serverData: data,
      purchaseId: purchaseId as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'version': 1,
    'productId': productId,
    'source': source,
    'serverData': serverData,
    'purchaseId': purchaseId,
  };

  /// This is evidence for re-verification only, not a native transaction.
  /// pendingCompletePurchase stays false; never pass it to store completion.
  PurchaseDetails forVerification() => PurchaseDetails(
    productID: productId,
    purchaseID: purchaseId,
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: serverData,
      source: source,
    ),
    transactionDate: null,
    status: PurchaseStatus.restored,
  );
}
