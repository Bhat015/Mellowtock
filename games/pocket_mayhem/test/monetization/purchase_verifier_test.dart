import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pocket_mayhem/services/monetization/purchase_verifier.dart';

class _Headers implements HttpHeaders {
  @override
  ContentType? contentType;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.statusCode, this.body);
  final String body;
  @override
  final int statusCode;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(utf8.encode(body)).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Request implements HttpClientRequest {
  _Request(this.response);
  final HttpClientResponse response;
  final body = StringBuffer();
  @override
  final headers = _Headers();
  @override
  bool followRedirects = true;
  @override
  void write(Object? object) => body.write(object);
  @override
  Future<HttpClientResponse> close() async => response;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Client implements HttpClient {
  _Client(int status, String body)
    : request = _Request(_Response(status, body));
  final _Request request;
  Uri? sentTo;
  bool closed = false;
  bool failConnection = false;
  @override
  Duration? connectionTimeout;
  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    sentTo = url;
    if (failConnection) {
      throw const SocketException('synthetic connection error');
    }
    return request;
  }

  @override
  void close({bool force = false}) => closed = force;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PurchaseDetails _purchase({String product = 'remove_ads'}) => PurchaseDetails(
  purchaseID: 'synthetic-order-id',
  productID: product,
  verificationData: PurchaseVerificationData(
    localVerificationData: 'local-data-must-not-be-sent',
    serverVerificationData: 'synthetic-server-evidence',
    source: 'google_play',
  ),
  transactionDate: null,
  status: PurchaseStatus.restored,
);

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

  test(
    'HTTP verification sends the server contract, rejects redirects and closes transport',
    () async {
      final endpoint = Uri.parse('https://verifier.example/verifyPurchase');
      final client = _Client(
        200,
        jsonEncode({
          'status': 'valid',
          'productId': 'remove_ads',
          'entitlement': 'remove_ads',
        }),
      );
      final result = await HttpOverrides.runZoned(
        () => HttpPurchaseVerifier(
          endpoint: endpoint,
          productId: 'remove_ads',
        ).verify(_purchase()),
        createHttpClient: (_) => client,
      );
      expect(result.status, VerificationStatus.valid);
      expect(client.sentTo, endpoint);
      expect(client.request.followRedirects, false);
      expect(client.request.headers.contentType?.mimeType, 'application/json');
      expect(jsonDecode(client.request.body.toString()), {
        'schemaVersion': 1,
        'productId': 'remove_ads',
        'purchaseId': 'synthetic-order-id',
        'source': 'google_play',
        'verificationData': 'synthetic-server-evidence',
      });
      expect(client.closed, true);
    },
  );

  test(
    'HTTP errors, redirects, malformed and oversized replies preserve uncertainty',
    () async {
      for (final client in [
        _Client(503, '{"status":"revoked"}'),
        _Client(302, '{"status":"valid"}'),
        _Client(200, '{invalid'),
        _Client(200, '[]'),
        _Client(200, 'x' * 65537),
        _Client(200, '{}')..failConnection = true,
      ]) {
        final result = await HttpOverrides.runZoned(
          () => HttpPurchaseVerifier(
            endpoint: Uri.parse('https://verifier.example/verifyPurchase'),
            productId: 'remove_ads',
          ).verify(_purchase()),
          createHttpClient: (_) => client,
        );
        expect(result.status, VerificationStatus.unavailable);
        expect(client.closed, true);
      }
    },
  );

  test(
    'unsafe endpoint configuration never changes purchase ownership or sends evidence',
    () async {
      var connections = 0;
      for (final endpoint in [
        'http://verifier.example/verifyPurchase',
        'https://user:password@verifier.example/verifyPurchase',
        'https://verifier.example/verifyPurchase?key=value',
        'https://verifier.example/verifyPurchase#fragment',
        'https://verifier.example:0/verifyPurchase',
        'https://verifier.example:99999/verifyPurchase',
      ]) {
        final result = await HttpOverrides.runZoned(
          () => HttpPurchaseVerifier(
            endpoint: Uri.parse(endpoint),
            productId: 'remove_ads',
          ).verify(_purchase()),
          createHttpClient: (_) {
            connections++;
            return _Client(200, '{}');
          },
        );
        expect(result.status, VerificationStatus.unavailable);
      }
      expect(connections, 0);
      final wrongProduct = await HttpPurchaseVerifier(
        endpoint: Uri.parse('https://verifier.example'),
        productId: 'remove_ads',
      ).verify(_purchase(product: 'other_product'));
      expect(wrongProduct.status, VerificationStatus.rejected);
    },
  );
}
