import 'dart:async';
import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pocket_mayhem/services/monetization/monetization_controller.dart';
import 'package:pocket_mayhem/services/monetization/purchase_store.dart';
import 'package:pocket_mayhem/services/monetization/purchase_verifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store implements PurchaseStore {
  final events = StreamController<List<PurchaseDetails>>.broadcast(sync: true);
  final restores = Queue<Future<void> Function()>();
  final availability = Queue<Future<bool> Function()>();
  final products = Queue<Future<ProductDetailsResponse> Function()>();
  int restoreCount = 0;
  int completionCount = 0;
  bool failCompletion = false;

  @override
  Stream<List<PurchaseDetails>> get purchases => events.stream;
  @override
  Future<bool> isAvailable() async =>
      availability.isEmpty ? true : await availability.removeFirst()();
  @override
  Future<ProductDetailsResponse> queryProducts(Set<String> ids) async =>
      products.isNotEmpty
      ? await products.removeFirst()()
      : ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'remove_ads',
              title: 'Remove ads',
              description: 'Test fixture only',
              price: '₹149',
              rawPrice: 149,
              currencyCode: 'INR',
            ),
          ],
          notFoundIDs: [],
        );
  @override
  Future<void> restore() async {
    restoreCount++;
    if (restores.isNotEmpty) {
      await restores.removeFirst()();
    } else {
      events.add([]);
    }
  }

  @override
  Future<bool> buy(ProductDetails product) async => true;
  @override
  Future<void> complete(PurchaseDetails purchase) async {
    completionCount++;
    if (failCompletion) throw const PurchaseCompletionException();
    purchase.pendingCompletePurchase = false;
  }
}

class _Verifier implements PurchaseVerifier {
  final statuses = Queue<VerificationStatus>();
  final evidence = <String>[];

  @override
  Future<PurchaseVerification> verify(PurchaseDetails purchase) async {
    evidence.add(purchase.verificationData.serverVerificationData);
    return PurchaseVerification(
      statuses.isEmpty ? VerificationStatus.valid : statuses.removeFirst(),
    );
  }
}

PurchaseDetails _restoredPurchase({String token = 'test-store-evidence'}) =>
    PurchaseDetails(
      purchaseID: 'test-transaction',
      productID: 'remove_ads',
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: token,
        source: 'google_play',
      ),
      transactionDate: null,
      status: PurchaseStatus.restored,
    )..pendingCompletePurchase = true;

MonetizationController _controller(
  _Store store,
  _Verifier verifier, {
  Duration timeout = const Duration(seconds: 1),
  Duration serviceTimeout = const Duration(seconds: 1),
}) => MonetizationController(
  store: store,
  verifier: verifier,
  billingEnabled: true,
  productId: 'remove_ads',
  restoreTimeout: timeout,
  serviceTimeout: serviceTimeout,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final stage in ['availability', 'product query']) {
    test('stalled $stage is bounded and restore can reconnect', () async {
      final store = _Store();
      final availability = Completer<bool>();
      final products = Completer<ProductDetailsResponse>();
      if (stage == 'availability') {
        store.availability.add(() => availability.future);
      } else {
        store.products.add(() => products.future);
      }
      final controller = _controller(
        store,
        _Verifier(),
        serviceTimeout: const Duration(milliseconds: 10),
      );
      await controller.initialize();
      await controller.platformServicesReady.timeout(
        const Duration(seconds: 1),
      );
      expect(controller.ownershipUnresolved, isTrue);
      expect(controller.purchaseAvailable, isFalse);
      expect(controller.statusMessage, contains('store is unavailable'));
      await controller.restorePurchases();
      expect(controller.ownershipUnresolved, isFalse);
      expect(controller.purchaseAvailable, isTrue);
      // An abandoned platform response cannot replace the recovered state.
      availability.complete(false);
      products.complete(
        ProductDetailsResponse(productDetails: [], notFoundIDs: ['remove_ads']),
      );
      await Future<void>.delayed(Duration.zero);
      expect(controller.purchaseAvailable, isTrue);
      controller.dispose();
      await store.events.close();
    });
  }

  test('a temporarily missing product is queried again on restore', () async {
    final store = _Store()
      ..products.add(
        () async => ProductDetailsResponse(
          productDetails: [],
          notFoundIDs: ['remove_ads'],
        ),
      );
    final controller = _controller(store, _Verifier());
    await controller.initialize();
    await controller.platformServicesReady;
    expect(controller.purchaseAvailable, isFalse);
    await controller.restorePurchases();
    expect(controller.purchaseAvailable, isTrue);
    expect(controller.priceLabel, '₹149');
    expect(controller.statusMessage, contains('No ad-free purchase was found'));
    controller.dispose();
    await store.events.close();
  });

  test(
    'native completion without its delayed batch keeps ownership unknown',
    () async {
      final store = _Store()..restores.add(() async {});
      final controller = _controller(store, _Verifier());
      await controller.initialize();
      await Future<void>.delayed(Duration.zero);
      expect(controller.ownershipUnresolved, isTrue);
      expect(controller.purchaseAvailable, isFalse);
      expect(controller.adsRemoved, isFalse);
      store.events.add([_restoredPurchase()]);
      await controller.platformServicesReady;
      expect(controller.adsRemoved, isTrue);
      expect(controller.ownershipUnresolved, isFalse);
      expect(store.completionCount, 1);
      controller.dispose();
      await store.events.close();
    },
  );

  test(
    'missing batch times out to unknown, never absence of ownership',
    () async {
      final store = _Store()..restores.add(() async {});
      final controller = _controller(
        store,
        _Verifier(),
        timeout: const Duration(milliseconds: 10),
      );
      await controller.initialize();
      await controller.platformServicesReady;
      expect(controller.ownershipUnresolved, isTrue);
      expect(controller.adsRemoved, isFalse);
      expect(controller.purchaseAvailable, isFalse);
      expect(controller.statusMessage, contains('Could not check'));
      controller.dispose();
      await store.events.close();
    },
  );

  test(
    'two simultaneous restore requests produce only one native restore',
    () async {
      final store = _Store();
      final controller = _controller(store, _Verifier());
      await controller.initialize();
      await controller.platformServicesReady;
      store.restores.add(() async {});
      final first = controller.restorePurchases();
      final second = controller.restorePurchases();
      await Future<void>.delayed(Duration.zero);
      expect(store.restoreCount, 2); // One initial check and one user request.
      store.events.add([]);
      await Future.wait([first, second]);
      expect(controller.ownershipUnresolved, isFalse);
      controller.dispose();
      await store.events.close();
    },
  );

  test(
    'empty restore re-verifies cached evidence and applies server revocation',
    () async {
      final store = _Store();
      store.restores.add(() async => store.events.add([_restoredPurchase()]));
      final verifier = _Verifier()
        ..statuses.addAll([
          VerificationStatus.valid,
          VerificationStatus.revoked,
        ]);
      final controller = _controller(store, verifier);
      await controller.initialize();
      await controller.platformServicesReady;
      expect(controller.adsRemoved, isTrue);
      await controller
          .restorePurchases(); // Store now returns an empty snapshot.
      expect(verifier.evidence, ['test-store-evidence', 'test-store-evidence']);
      expect(controller.adsRemoved, isFalse);
      expect(controller.ownershipUnresolved, isFalse);
      expect(store.completionCount, 1); // Cached evidence is not a transaction.
      controller.dispose();
      await store.events.close();
    },
  );

  test(
    'cached evidence across restart grants nothing while verifier is offline',
    () async {
      final store = _Store();
      store.restores.add(() async => store.events.add([_restoredPurchase()]));
      final first = _controller(store, _Verifier());
      await first.initialize();
      await first.platformServicesReady;
      expect(first.adsRemoved, isTrue);
      first.dispose();
      await Future<void>.delayed(Duration.zero);
      final secondStore = _Store();
      final unavailable = _Verifier()
        ..statuses.add(VerificationStatus.unavailable);
      final second = _controller(secondStore, unavailable);
      await second.initialize();
      await second.platformServicesReady;
      expect(unavailable.evidence, ['test-store-evidence']);
      expect(second.adsRemoved, isFalse);
      expect(second.ownershipUnresolved, isTrue);
      expect(secondStore.completionCount, 0);
      second.dispose();
      await store.events.close();
      await secondStore.events.close();
    },
  );

  test('unverified purchase is neither granted nor acknowledged', () async {
    final store = _Store();
    store.restores.add(() async => store.events.add([_restoredPurchase()]));
    final verifier = _Verifier()..statuses.add(VerificationStatus.unavailable);
    final controller = _controller(store, verifier);
    await controller.initialize();
    await controller.platformServicesReady;
    expect(controller.adsRemoved, isFalse);
    expect(controller.ownershipUnresolved, isTrue);
    expect(store.completionCount, 0);
    controller.dispose();
    await store.events.close();
  });

  test(
    'native confirmation failure retains verified ownership and retries on restore',
    () async {
      final purchase = _restoredPurchase();
      final store = _Store()..failCompletion = true;
      store.restores.add(() async => store.events.add([purchase]));
      final controller = _controller(store, _Verifier());
      await controller.initialize();
      await controller.platformServicesReady;
      expect(controller.adsRemoved, isTrue);
      expect(controller.ownershipUnresolved, isTrue);
      expect(controller.purchaseAvailable, isFalse);
      expect(purchase.pendingCompletePurchase, isTrue);
      expect(store.completionCount, 1);
      expect(
        controller.statusMessage,
        contains('Store confirmation will retry'),
      );
      store.failCompletion = false;
      store.restores.add(() async => store.events.add([purchase]));
      await controller.restorePurchases();
      expect(controller.adsRemoved, isTrue);
      expect(controller.ownershipUnresolved, isFalse);
      expect(purchase.pendingCompletePurchase, isFalse);
      expect(store.completionCount, 2);
      controller.dispose();
      await store.events.close();
    },
  );

  test(
    'late revocation of an old token preserves the replacement purchase',
    () async {
      final store = _Store();
      store.restores.add(
        () async => store.events.add([_restoredPurchase(token: 'old-token')]),
      );
      final verifier = _Verifier()
        ..statuses.addAll([
          VerificationStatus.valid,
          VerificationStatus.valid,
          VerificationStatus.revoked,
        ]);
      final controller = _controller(store, verifier);
      await controller.initialize();
      await controller.platformServicesReady;
      store.events.add([_restoredPurchase(token: 'replacement-token')]);
      await Future<void>.delayed(Duration.zero);
      expect(controller.adsRemoved, isTrue);
      store.events.add([_restoredPurchase(token: 'old-token')]);
      await Future<void>.delayed(Duration.zero);
      expect(controller.adsRemoved, isTrue);
      expect(controller.ownershipUnresolved, isFalse);
      await controller.restorePurchases();
      expect(verifier.evidence.last, 'replacement-token');
      expect(controller.adsRemoved, isTrue);
      controller.dispose();
      await store.events.close();
    },
  );

  test(
    'one valid token does not resolve another outstanding verification',
    () async {
      final store = _Store();
      final verifier = _Verifier()
        ..statuses.addAll([
          VerificationStatus.unavailable,
          VerificationStatus.valid,
        ]);
      final controller = _controller(store, verifier);
      await controller.initialize();
      await controller.platformServicesReady;
      store.events.add([_restoredPurchase(token: 'unresolved-token')]);
      await Future<void>.delayed(Duration.zero);
      expect(controller.ownershipUnresolved, isTrue);
      expect(controller.purchaseAvailable, isFalse);
      store.events.add([_restoredPurchase(token: 'verified-token')]);
      await Future<void>.delayed(Duration.zero);
      expect(controller.adsRemoved, isTrue);
      expect(controller.ownershipUnresolved, isTrue);
      controller.dispose();
      await store.events.close();
    },
  );
}
