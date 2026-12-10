import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';

enum VerificationStatus { valid, revoked, rejected, unavailable }

class PurchaseVerification {
  const PurchaseVerification(this.status);

  final VerificationStatus status;

  /// A malformed, mismatched or merely pending response never grants access.
  factory PurchaseVerification.fromJson(
    Map<String, dynamic> json, {
    required String expectedProductId,
  }) {
    if (json['productId'] != expectedProductId ||
        json['entitlement'] != 'remove_ads') {
      return const PurchaseVerification(VerificationStatus.unavailable);
    }
    return PurchaseVerification(switch (json['status']) {
      'valid' => VerificationStatus.valid,
      'revoked' => VerificationStatus.revoked,
      'rejected' => VerificationStatus.rejected,
      _ => VerificationStatus.unavailable,
    });
  }
}

abstract interface class PurchaseVerifier {
  Future<PurchaseVerification> verify(PurchaseDetails purchase);
}

/// The server must contact the store; a 200 response alone is insufficient.
/// Credentials for the Play Developer API must never be bundled in the app.
class HttpPurchaseVerifier implements PurchaseVerifier {
  HttpPurchaseVerifier({required this.endpoint, required this.productId});

  final Uri endpoint;
  final String productId;

  @override
  Future<PurchaseVerification> verify(PurchaseDetails purchase) async {
    if (purchase.productID != productId) {
      return const PurchaseVerification(VerificationStatus.rejected);
    }
    if (endpoint.scheme != 'https' ||
        endpoint.host.isEmpty ||
        endpoint.userInfo.isNotEmpty ||
        endpoint.hasQuery ||
        endpoint.hasFragment) {
      // A broken deployment URL says nothing about the owner's purchase.
      return const PurchaseVerification(VerificationStatus.unavailable);
    }
    try {
      if (endpoint.port < 1 || endpoint.port > 65535) {
        return const PurchaseVerification(VerificationStatus.unavailable);
      }
    } on FormatException {
      return const PurchaseVerification(VerificationStatus.unavailable);
    }
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      return await _send(client, purchase).timeout(const Duration(seconds: 12));
    } on Object {
      return const PurchaseVerification(VerificationStatus.unavailable);
    } finally {
      client.close(force: true);
    }
  }

  Future<PurchaseVerification> _send(
    HttpClient client,
    PurchaseDetails purchase,
  ) async {
    final request = await client.postUrl(endpoint);
    request.followRedirects = false;
    request.headers.contentType = ContentType.json;
    request.write(
      jsonEncode(<String, Object?>{
        'schemaVersion': 1,
        'productId': productId,
        'purchaseId': purchase.purchaseID,
        'source': purchase.verificationData.source,
        'verificationData': purchase.verificationData.serverVerificationData,
      }),
    );
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      return const PurchaseVerification(VerificationStatus.unavailable);
    }
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
      if (bytes.length > 65536) {
        return const PurchaseVerification(VerificationStatus.unavailable);
      }
    }
    final body = jsonDecode(utf8.decode(bytes));
    if (body is! Map<String, dynamic>) {
      return const PurchaseVerification(VerificationStatus.unavailable);
    }
    return PurchaseVerification.fromJson(body, expectedProductId: productId);
  }
}
