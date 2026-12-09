import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/services/monetization/purchase_verifier.dart';

void main() {
  PurchaseVerification parse(Map<String, dynamic> body) =>
      PurchaseVerification.fromJson(body, expectedProductId: 'remove_ads');

  test(
    'only explicit valid result for the right entitlement grants ownership',
    () {
      expect(
        parse({
          'status': 'valid',
          'productId': 'remove_ads',
          'entitlement': 'remove_ads',
        }).status,
        VerificationStatus.valid,
      );
      for (final body in <Map<String, dynamic>>[
        {},
        {'success': true},
        {'status': 'valid', 'productId': 'some_other_product'},
        {
          'status': 'pending',
          'productId': 'remove_ads',
          'entitlement': 'remove_ads',
        },
        {'status': 'valid', 'productId': 'remove_ads', 'entitlement': 'coins'},
      ]) {
        expect(parse(body).status, VerificationStatus.unavailable);
      }
    },
  );

  test(
    'authoritative revocation is distinguished from an unavailable server',
    () {
      expect(
        parse({
          'status': 'revoked',
          'productId': 'remove_ads',
          'entitlement': 'remove_ads',
        }).status,
        VerificationStatus.revoked,
      );
      expect(
        parse({
          'status': 'temporary_error',
          'productId': 'remove_ads',
          'entitlement': 'remove_ads',
        }).status,
        VerificationStatus.unavailable,
      );
    },
  );
}
