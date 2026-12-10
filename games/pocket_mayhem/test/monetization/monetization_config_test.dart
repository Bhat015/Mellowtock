import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/services/monetization/monetization_config.dart';

void main() {
  test(
    'verifier URL rejects malformed ports and all URL credential/query forms',
    () {
      for (final endpoint in [
        '',
        'http://billing.mellowtock.app/verify',
        'https://billing.mellowtock.app:invalid/verify',
        'https://billing.mellowtock.app:99999/verify',
        'https://billing.mellowtock.app:0/verify',
        'https://billing.mellowtock.app:-1/verify',
        'https://user:password@billing.mellowtock.app/verify',
        'https://@billing.mellowtock.app/verify',
        'https://billing.mellowtock.app/verify?',
        'https://billing.mellowtock.app/verify?token=secret',
        'https://billing.mellowtock.app/verify#',
        'https://example.com/verify',
        'https://localhost/verify',
      ]) {
        expect(
          MonetizationConfig.parseVerifierUri(endpoint),
          isNull,
          reason: endpoint,
        );
      }
    },
  );

  test(
    'valid verifier HTTPS endpoints accept default and explicit usable ports',
    () {
      for (final endpoint in [
        'https://billing.mellowtock.app/verify',
        'https://billing.mellowtock.app:443/verify',
        'https://billing.mellowtock.app:8443/verify',
      ]) {
        expect(
          MonetizationConfig.parseVerifierUri(endpoint),
          Uri.parse(endpoint),
        );
      }
    },
  );
}
