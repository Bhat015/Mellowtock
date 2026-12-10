import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pocket_mayhem/services/monetization/purchase_evidence.dart';

void main() {
  const evidence = PurchaseEvidence(
    productId: 'remove_ads',
    source: 'google_play',
    serverData: 'synthetic-play-token',
    purchaseId: 'synthetic-order',
  );

  test(
    'cached evidence round trips solely as a non-completable verification request',
    () {
      final parsed = PurchaseEvidence.fromJson(
        evidence.toJson(),
        expectedProductId: 'remove_ads',
      )!;
      final request = parsed.forVerification();
      expect(
        request.verificationData.serverVerificationData,
        'synthetic-play-token',
      );
      expect(request.status, PurchaseStatus.restored);
      expect(request.pendingCompletePurchase, isFalse);
    },
  );

  test('invalid cached evidence cannot become a verification request', () {
    for (final change in <Map<String, Object?>>[
      {'version': 2},
      {'productId': 'wrong'},
      {'source': 'unknown'},
      {'serverData': ''},
      {'serverData': 'x' * 4097},
      {'serverData': 'synthetic-play-token\n'},
      {'purchaseId': 'x' * 257},
      {'purchaseId': 42},
    ]) {
      expect(
        PurchaseEvidence.fromJson({
          ...evidence.toJson(),
          ...change,
        }, expectedProductId: 'remove_ads'),
        isNull,
      );
    }
  });
}
