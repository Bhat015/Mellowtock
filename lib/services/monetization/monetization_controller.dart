import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ad_policy.dart';
import 'monetization_config.dart';
import 'purchase_verifier.dart';
import 'purchase_evidence.dart';
import 'purchase_store.dart';

/// Monetization never gates game access. Local builds have no ads or sales.
class MonetizationController extends ChangeNotifier
    with WidgetsBindingObserver {
  MonetizationController({
    @visibleForTesting PurchaseStore? store,
    @visibleForTesting PurchaseVerifier? verifier,
    @visibleForTesting String? productId,
    @visibleForTesting bool? billingEnabled,
    @visibleForTesting Duration restoreTimeout = const Duration(seconds: 20),
  }) : _store = store ?? PlatformPurchaseStore(),
       _verifier = verifier,
       _productIdOverride = productId,
       _billingEnabledOverride = billingEnabled,
       _restoreTimeout = restoreTimeout;

  static const _policyKey = 'pocket_mayhem.monetization.policy.v1';
  static const _evidenceKey = 'pocket_mayhem.monetization.evidence.v1';
  final PurchaseStore _store;
  final String? _productIdOverride;
  final bool? _billingEnabledOverride;
  final Duration _restoreTimeout;
  PurchaseEvidence? _lastEvidence;
  Completer<List<PurchaseDetails>>? _restoreBatch;
  Future<void>? _platformInitialization;
  bool _connectingStore = false;
  String get _productId =>
      _productIdOverride ?? MonetizationConfig.removeAdsProductId;
  bool get _billingConfigured =>
      _billingEnabledOverride ?? MonetizationConfig.billingConfigured;

  @visibleForTesting
  Future<void> get platformServicesReady =>
      _platformInitialization ?? Future<void>.value();

  @visibleForTesting
  bool get ownershipUnresolved => _ownershipUncertain || _checkingOwnership;
  AdPolicy _policy = AdPolicy();
  SharedPreferences? _preferences;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  Future<void> _purchaseQueue = Future<void>.value();
  Future<void> _saveQueue = Future<void>.value();
  final Map<String, PurchaseDetails> _unverifiedPurchases = {};
  ProductDetails? _removeAdsProduct;
  PurchaseVerifier? _verifier;
  InterstitialAd? _interstitial;
  DateTime? _adLoadedAt;
  DateTime? _lastAdLoadAttempt;
  Completer<void>? _adDismissed;
  bool _initialized = false;
  bool _disposed = false;
  bool _foreground = true;
  bool _storeAvailable = false;
  bool _adsRemoved = false;
  bool _purchasePending = false;
  bool _checkingOwnership = false;
  bool _ownershipUncertain = false;
  bool _privacyOptionsRequired = false;
  bool _consentAllowsAds = false;
  bool _adsInitialized = false;
  bool _consentInProgress = false;
  bool _adLoading = false;
  bool _showingAd = false;
  bool _nextInProgress = false;
  int _unsavedPlayMs = 0;
  String? _statusMessage;

  bool get adsRemoved => _adsRemoved;
  bool get purchaseAvailable =>
      _billingConfigured &&
      _storeAvailable &&
      _removeAdsProduct != null &&
      !_purchasePending &&
      !_checkingOwnership &&
      !_adsRemoved;
  String? get priceLabel => _removeAdsProduct?.price;
  String? get statusMessage => _statusMessage;
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  bool get _adsMayRun =>
      !_disposed &&
      _foreground &&
      !_adsRemoved &&
      !_purchasePending &&
      !_checkingOwnership &&
      !_ownershipUncertain &&
      MonetizationConfig.adsConfigured &&
      _consentAllowsAds &&
      _adsInitialized;

  Future<void> initialize() async {
    if (_initialized || _disposed) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    try {
      _preferences = await SharedPreferences.getInstance();
      final raw = _preferences?.getString(_policyKey);
      if (raw != null) {
        final json = jsonDecode(raw);
        if (json is Map<String, dynamic>) _policy = AdPolicy.fromJson(json);
      }
    } on Object {
      // Corrupt or unavailable preferences start a fresh protected experience.
      _policy = AdPolicy();
    }
    try {
      final rawEvidence = _preferences?.getString(_evidenceKey);
      if (rawEvidence != null) {
        final json = jsonDecode(rawEvidence);
        if (json is Map<String, dynamic>) {
          _lastEvidence = PurchaseEvidence.fromJson(
            json,
            expectedProductId: _productId,
          );
        }
      }
    } on Object {
      // Invalid cached evidence cannot grant ownership or break restoration.
      _lastEvidence = null;
    }
    if (_disposed) return;
    _policy.observeActivity(DateTime.now());
    _ownershipUncertain = _billingConfigured;
    _persistPolicy();
    // Store/consent networking must not delay opening the game.
    _platformInitialization = _initializePlatformServices();
    unawaited(_platformInitialization);
  }

  Future<void> _initializePlatformServices() async {
    if (_billingConfigured) {
      _verifier ??= HttpPurchaseVerifier(
        endpoint: MonetizationConfig.verifierUri!,
        productId: _productId,
      );
      _purchaseSubscription = _store.purchases.listen(
        _enqueuePurchases,
        onError: (Object _) {
          _ownershipUncertain = true;
          _purchasePending = false;
          _statusMessage = 'The store is unavailable. You can keep playing.';
          _notify();
        },
      );
      await _connectStore();
    }
    if (!_disposed && MonetizationConfig.adsConfigured && !_adsRemoved) {
      await _refreshConsent();
    }
  }

  Future<void> _connectStore() async {
    if (_connectingStore || _disposed) return;
    _connectingStore = true;
    try {
      _storeAvailable = await _store.isAvailable();
      if (_disposed) return;
      if (!_storeAvailable) {
        _ownershipUncertain = true;
        _statusMessage = 'The store is unavailable. You can keep playing.';
        _notify();
        return;
      }
      final response = await _store.queryProducts({_productId});
      if (_disposed) return;
      for (final product in response.productDetails) {
        if (product.id == _productId) {
          _removeAdsProduct = product;
        }
      }
      if (_removeAdsProduct == null) {
        _statusMessage = 'Purchases are not available right now.';
      }
      await _restore(showFeedback: false);
    } on Object {
      _ownershipUncertain = true;
      _statusMessage = 'The store is unavailable. You can keep playing.';
    } finally {
      _connectingStore = false;
    }
    _notify();
  }

  void trackActivePlay(Duration duration) {
    if (!_initialized ||
        _disposed ||
        !_foreground ||
        _showingAd ||
        duration.isNegative) {
      return;
    }
    // Ignore a suspended frame rather than counting time in the background.
    if (duration > const Duration(seconds: 2)) return;
    _policy.observeActivity(DateTime.now());
    _policy.trackActivePlay(duration);
    _unsavedPlayMs += duration.inMilliseconds;
    if (_unsavedPlayMs >= 10000) {
      _unsavedPlayMs = 0;
      _persistPolicy();
    }
    // Preload opportunistically; never wait for an ad on a Next tap.
    if (_policy.lifetimeActivePlayMs >=
        AdPolicy.firstExperience.inMilliseconds) {
      _preloadAd();
    }
  }

  bool recordLevelCompletion(String id) {
    final first = _policy.recordLevelCompletion(id);
    _policy.observeActivity(DateTime.now());
    _persistPolicy();
    return first;
  }

  /// Call only from the explicit Next action on a successful level result.
  /// Callers must also disable their Next button while this Future is pending.
  Future<void> beforeNextLevel({required bool firstCompletion}) async {
    if (_nextInProgress || _disposed) return;
    _nextInProgress = true;
    try {
      final now = DateTime.now().toUtc();
      if (!_adsMayRun ||
          !_policy.canShow(firstCompletion: firstCompletion, now: now)) {
        return;
      }
      final ad = _interstitial;
      final loadedAt = _adLoadedAt;
      if (ad == null ||
          loadedAt == null ||
          now.difference(loadedAt) >= const Duration(minutes: 50)) {
        _disposeLoadedAd();
        _preloadAd();
        return;
      }
      _interstitial = null;
      _adLoadedAt = null;
      _showingAd = true;
      final dismissed = Completer<void>();
      _adDismissed = dismissed;
      var recorded = false;
      void finished() {
        ad.dispose();
        _showingAd = false;
        _adDismissed = null;
        if (!dismissed.isCompleted) dismissed.complete();
      }

      ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
        onAdShowedFullScreenContent: (_) {
          if (!recorded) {
            recorded = true;
            _policy.recordAdShown(DateTime.now());
            _persistPolicy();
          }
        },
        onAdFailedToShowFullScreenContent: (_, _) => finished(),
        onAdDismissedFullScreenContent: (_) => finished(),
      );
      try {
        await ad.show();
        await dismissed.future;
      } on Object {
        finished();
      }
    } finally {
      _nextInProgress = false;
    }
  }

  void _preloadAd() {
    if (!_adsMayRun || _adLoading || _interstitial != null || _showingAd) {
      return;
    }
    final now = DateTime.now().toUtc();
    if (_lastAdLoadAttempt != null &&
        now.difference(_lastAdLoadAttempt!) < const Duration(minutes: 1)) {
      return;
    }
    _lastAdLoadAttempt = now;
    _adLoading = true;
    unawaited(
      InterstitialAd.load(
        adUnitId: MonetizationConfig.interstitialId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _adLoading = false;
            if (!_adsMayRun) {
              ad.dispose();
              return;
            }
            _interstitial = ad;
            _adLoadedAt = DateTime.now().toUtc();
          },
          onAdFailedToLoad: (_) => _adLoading = false,
        ),
      ).catchError((Object _) {
        _adLoading = false;
      }),
    );
  }

  Future<void> _refreshConsent() async {
    if (_disposed ||
        _consentInProgress ||
        !MonetizationConfig.adsConfigured ||
        _adsRemoved) {
      return;
    }
    _consentInProgress = true;
    final completed = Completer<void>();
    void finish() {
      if (!completed.isCompleted) completed.complete();
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          if (_disposed || completed.isCompleted) {
            finish();
            return;
          }
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) => finish());
          } on Object {
            finish();
          }
        },
        (_) => finish(),
      );
      await completed.future.timeout(const Duration(seconds: 30));
      if (_disposed) return;
      _privacyOptionsRequired =
          await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      _consentAllowsAds = await ConsentInformation.instance.canRequestAds();
      if (_consentAllowsAds && !_adsInitialized) {
        await MobileAds.instance.initialize();
        _adsInitialized = true;
      }
      _preloadAd();
    } on Object {
      // Consent/service failure leaves gameplay accessible and ads suppressed.
      _consentAllowsAds = false;
      finish();
    } finally {
      _consentInProgress = false;
      _notify();
    }
  }

  Future<void> showPrivacyOptions() async {
    if (!_privacyOptionsRequired || _disposed) return;
    _disposeLoadedAd();
    _consentAllowsAds = false;
    final completed = Completer<void>();
    try {
      await ConsentForm.showPrivacyOptionsForm((_) {
        if (!completed.isCompleted) completed.complete();
      });
      await completed.future;
      if (_disposed) return;
      _consentAllowsAds = await ConsentInformation.instance.canRequestAds();
      _preloadAd();
    } on Object {
      _consentAllowsAds = false;
    }
    _notify();
  }

  Future<void> buyRemoveAds() async {
    if (!purchaseAvailable || _disposed) return;
    _purchasePending = true;
    _statusMessage = 'Opening the store…';
    _disposeLoadedAd();
    _notify();
    try {
      final started = await _store.buy(_removeAdsProduct!);
      if (!started) {
        _purchasePending = false;
        _statusMessage = 'The purchase could not start. Please try again.';
      }
    } on Object {
      _purchasePending = false;
      _statusMessage = 'The purchase could not start. Please try again.';
    }
    _notify();
  }

  Future<void> restorePurchases() async {
    if (!_billingConfigured || _disposed) {
      _statusMessage = 'Purchases are not available in this build.';
      _notify();
      return;
    }
    if (!_storeAvailable) {
      await _connectStore();
      return;
    }
    await _restore(showFeedback: true);
  }

  Future<void> _restore({required bool showFeedback}) async {
    if (_checkingOwnership || _disposed) return;
    _checkingOwnership = true;
    _ownershipUncertain = true;
    final batch = Completer<List<PurchaseDetails>>();
    _restoreBatch = batch;
    if (showFeedback) _statusMessage = 'Checking your purchases…';
    _notify();
    try {
      List<PurchaseDetails>? snapshot;
      // Native method completion does not prove Dart received its events.
      // Wait for both the explicit restored batch (possibly empty) and success.
      // A missing batch times out to unknown, never to "not owned".
      await Future.wait<void>([
        _store.restore(),
        batch.future.then((value) => snapshot = value),
      ]).timeout(_restoreTimeout);
      await _drainPurchaseQueue();
      if (_disposed) return;
      final hasCurrentPurchase = snapshot!.any(
        (purchase) => purchase.productID == _productId,
      );
      final evidence = _lastEvidence;
      if (!hasCurrentPurchase && evidence != null) {
        // Refunded items may disappear from the store's owned-item query.
        // Re-verify previous evidence instead of silently retaining ownership
        // or interpreting an empty local snapshot as a refund.
        _enqueuePurchases([evidence.forVerification()]);
        await _drainPurchaseQueue();
      } else if (!hasCurrentPurchase) {
        _adsRemoved = false;
      }
      _ownershipUncertain = _unverifiedPurchases.isNotEmpty || _purchasePending;
      if (showFeedback && !_ownershipUncertain) {
        _statusMessage = _adsRemoved
            ? 'Your ad-free purchase is restored.'
            : 'No ad-free purchase was found for this store account.';
      }
    } on Object {
      _ownershipUncertain = true;
      _statusMessage = 'Could not check purchases. You can keep playing.';
    } finally {
      if (identical(_restoreBatch, batch)) _restoreBatch = null;
      _checkingOwnership = false;
      _notify();
    }
    _preloadAd();
  }

  void _enqueuePurchases(List<PurchaseDetails> purchases) {
    final batch = _restoreBatch;
    if (batch != null &&
        !batch.isCompleted &&
        (purchases.isEmpty ||
            purchases.every(
              (item) => item.status == PurchaseStatus.restored,
            ))) {
      batch.complete(List<PurchaseDetails>.of(purchases));
    }
    for (final purchase in purchases) {
      if (purchase.productID != _productId) continue;
      // Close the ad gate at event receipt, before any async verification work.
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored ||
          purchase.status == PurchaseStatus.pending) {
        _ownershipUncertain = true;
        _purchasePending = true;
        _disposeLoadedAd();
      }
      _purchaseQueue = _purchaseQueue
          .then((_) => _processPurchase(purchase))
          .catchError((Object _) {
            _ownershipUncertain = true;
            _purchasePending = false;
            _statusMessage =
                'Could not confirm the purchase. Please restore it.';
            _notify();
          });
    }
  }

  Future<void> _drainPurchaseQueue() async {
    while (!_disposed) {
      final pending = _purchaseQueue;
      await pending;
      if (identical(pending, _purchaseQueue)) return;
    }
  }

  Future<void> _processPurchase(PurchaseDetails purchase) async {
    if (_disposed) return;
    if (purchase.status == PurchaseStatus.pending) {
      _purchasePending = true;
      _ownershipUncertain = true;
      _statusMessage = 'Payment is pending. You can keep playing.';
      _notify();
      return;
    }
    if (purchase.status == PurchaseStatus.error ||
        purchase.status == PurchaseStatus.canceled) {
      _purchasePending = false;
      _ownershipUncertain = _unverifiedPurchases.isNotEmpty;
      _statusMessage = purchase.status == PurchaseStatus.canceled
          ? 'Purchase canceled.'
          : 'The purchase did not complete. Please try again.';
      _notify();
      return;
    }
    if (purchase.status != PurchaseStatus.purchased &&
        purchase.status != PurchaseStatus.restored) {
      return;
    }
    final verifier = _verifier;
    if (verifier == null) return;
    _purchasePending = true;
    _ownershipUncertain = true;
    _statusMessage = 'Confirming your purchase…';
    _disposeLoadedAd();
    _notify();
    final evidenceKey = purchase.verificationData.serverVerificationData;
    _unverifiedPurchases[evidenceKey] = purchase;
    final result = await verifier.verify(purchase);
    if (_disposed) return;
    switch (result.status) {
      case VerificationStatus.valid:
        _adsRemoved = true;
        _lastEvidence = PurchaseEvidence.fromPurchase(purchase);
        _persistEvidence();
        _unverifiedPurchases.remove(evidenceKey);
        _ownershipUncertain = false;
        _statusMessage = 'Ads removed. Thank you for supporting Pocket Mayhem.';
        if (purchase.pendingCompletePurchase) {
          try {
            await _store.complete(purchase);
          } on Object {
            // Store redelivery/manual restore retries acknowledgement.
            // The production verifier also acknowledges on the backend.
            _unverifiedPurchases[evidenceKey] = purchase;
            _statusMessage = 'Ads removed. Store confirmation will retry.';
          }
        }
      case VerificationStatus.revoked:
        _adsRemoved = false;
        _lastEvidence = null;
        _persistEvidence();
        _unverifiedPurchases.remove(evidenceKey);
        _ownershipUncertain = false;
        _statusMessage = 'This purchase is no longer active.';
      case VerificationStatus.rejected:
        if (_lastEvidence?.serverData == evidenceKey) {
          _lastEvidence = null;
          _adsRemoved = false;
          _persistEvidence();
        }
        _unverifiedPurchases.remove(evidenceKey);
        _ownershipUncertain = false;
        _statusMessage = 'The store could not verify this purchase.';
      case VerificationStatus.unavailable:
        _ownershipUncertain = true;
        _statusMessage = 'Confirmation is pending. You can keep playing.';
    }
    _purchasePending = false;
    _notify();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _policy.observeActivity(DateTime.now());
      if (_billingConfigured && !_showingAd) {
        unawaited(
          _storeAvailable ? _restore(showFeedback: false) : _connectStore(),
        );
      }
    } else {
      _persistPolicy();
    }
  }

  void _persistPolicy() {
    final preferences = _preferences;
    if (preferences == null) return;
    final snapshot = jsonEncode(_policy.toJson());
    _saveQueue = _saveQueue
        .then((_) async {
          await preferences.setString(_policyKey, snapshot);
        })
        .catchError((Object _) {
          // A preference write never prevents play or showing the next level.
        });
  }

  void _persistEvidence() {
    final preferences = _preferences;
    if (preferences == null) return;
    final evidence = _lastEvidence;
    final snapshot = evidence == null ? null : jsonEncode(evidence.toJson());
    _saveQueue = _saveQueue
        .then((_) async {
          if (snapshot == null) {
            await preferences.remove(_evidenceKey);
          } else {
            await preferences.setString(_evidenceKey, snapshot);
          }
        })
        .catchError((Object _) {
          // Native restoration still works if the evidence cache is unavailable.
        });
  }

  void _disposeLoadedAd() {
    _interstitial?.dispose();
    _interstitial = null;
    _adLoadedAt = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _persistPolicy();
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _purchaseSubscription?.cancel();
    _disposeLoadedAd();
    final dismissed = _adDismissed;
    if (dismissed != null && !dismissed.isCompleted) dismissed.complete();
    super.dispose();
  }
}
