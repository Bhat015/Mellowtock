import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ad_policy.dart';
import 'ad_privacy.dart';
import 'monetization_config.dart';
import 'purchase_verifier.dart';
import 'purchase_evidence.dart';
import 'purchase_store.dart';

enum ConsentSurface { hidden, home, settings }

/// Monetization never gates game access. Local builds have no ads or sales.
class MonetizationController extends ChangeNotifier
    with WidgetsBindingObserver {
  MonetizationController({
    @visibleForTesting PurchaseStore? store,
    @visibleForTesting PurchaseVerifier? verifier,
    @visibleForTesting String? productId,
    @visibleForTesting bool? billingEnabled,
    @visibleForTesting ConsentGateway? consent,
    @visibleForTesting AdsGateway? ads,
    @visibleForTesting bool? adsEnabled,
    @visibleForTesting SharedPreferences? preferences,
    @visibleForTesting Duration serviceTimeout = const Duration(seconds: 30),
    @visibleForTesting Duration restoreTimeout = const Duration(seconds: 20),
    @visibleForTesting bool? rewardedEnabled,
    this.onPurchaseVerified,
  }) : _rewardedEnabledOverride = rewardedEnabled,
       _store = store ?? PlatformPurchaseStore(),
       _verifier = verifier,
       _productIdOverride = productId,
       _billingEnabledOverride = billingEnabled,
       _restoreTimeout = restoreTimeout,
       _consent = consent ?? GoogleConsentGateway(),
       _ads = ads ?? GoogleAdsGateway(),
       _adsEnabledOverride = adsEnabled,
       _providedPreferences = preferences,
       _serviceTimeout = serviceTimeout;

  static const _policyKey = 'tidy_tuck.monetization.policy.v1';
  static const _evidenceKey = 'tidy_tuck.monetization.evidence.v1';

  /// Called once ownership of Remove Ads is verified (grants the hint gift).
  final void Function()? onPurchaseVerified;
  final bool? _rewardedEnabledOverride;
  RewardedVideo? _rewarded;
  bool _rewardedLoading = false;
  bool _showingRewarded = false;
  DateTime? _lastRewardedAttempt;
  final PurchaseStore _store;
  final ConsentGateway _consent;
  final AdsGateway _ads;
  final bool? _adsEnabledOverride;
  final Duration _serviceTimeout;
  final SharedPreferences? _providedPreferences;
  final Completer<void> _closed = Completer<void>();
  ConsentSurface _consentSurface = ConsentSurface.hidden;
  PrivacyDialog? _pendingConsentForm;
  PrivacyDialog? _shownConsentForm;
  bool _consentUiBusy = false;
  bool _consentRefreshRequested = false;
  int _consentGeneration = 0;
  int _adGeneration = 0;
  Future<void>? _adsInitialization;
  void Function()? _finishAd;
  bool get _adsConfigured =>
      _adsEnabledOverride ?? MonetizationConfig.adsConfigured;

  bool get consentUiBusy => _consentUiBusy;

  /// Set by the visible route, never inferred from elapsed frames/game time.
  void setConsentSurface(ConsentSurface surface) {
    if (_disposed) return;
    _consentSurface = surface;
    _presentPendingConsent();
  }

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
  FullscreenAd? _interstitial;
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
      !_ownershipUncertain &&
      !_consentUiBusy &&
      !_adsRemoved;
  String? get priceLabel => _removeAdsProduct?.price;
  String? get statusMessage => _statusMessage;
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  /// Build capabilities, independent of temporary store/consent availability.
  /// UI for a future monetized release must stay absent in the ad-free release.
  bool get adsConfigured => _adsConfigured;
  bool get billingConfigured => _billingConfigured;

  bool get _adsMayRun =>
      !_disposed &&
      _foreground &&
      !_adsRemoved &&
      !_purchasePending &&
      !_checkingOwnership &&
      !_ownershipUncertain &&
      _adsConfigured &&
      !_consentInProgress &&
      !_consentUiBusy &&
      _pendingConsentForm == null &&
      _consentAllowsAds &&
      _adsInitialized;

  Future<void> initialize() async {
    if (_initialized || _disposed) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    try {
      _preferences =
          _providedPreferences ?? await SharedPreferences.getInstance();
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
    _notify();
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
    _consentRefreshRequested = true;
    await _refreshConsent();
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
        _showingRewarded ||
        _consentUiBusy ||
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
        if (ad != null) _disposeLoadedAd();
        _preloadAd();
        return;
      }
      _interstitial = null;
      _adLoadedAt = null;
      _showingAd = true;
      final dismissed = Completer<void>();
      _adDismissed = dismissed;
      var recorded = false;
      var finishedOnce = false;
      void finished() {
        if (finishedOnce) return;
        finishedOnce = true;
        ad.dispose();
        _showingAd = false;
        _adDismissed = null;
        _finishAd = null;
        if (!dismissed.isCompleted) dismissed.complete();
      }

      _finishAd = finished;
      try {
        // A stuck platform method must not prevent dispose from releasing Next.
        unawaited(
          ad
              .show(
                onShown: () {
                  if (!recorded && !finishedOnce && !_disposed) {
                    recorded = true;
                    _policy.recordAdShown(DateTime.now());
                    _persistPolicy();
                  }
                },
                onFailed: finished,
                onDismissed: finished,
              )
              .catchError((Object _) => finished()),
        );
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
    // Do not request ads during the protected opening experience either.
    if (_policy.lifetimeActivePlayMs <
        AdPolicy.firstExperience.inMilliseconds) {
      return;
    }
    final now = DateTime.now().toUtc();
    if (_lastAdLoadAttempt != null &&
        now.difference(_lastAdLoadAttempt!) < const Duration(minutes: 1)) {
      return;
    }
    _lastAdLoadAttempt = now;
    _adLoading = true;
    final generation = _adGeneration;
    var expired = false;
    unawaited(() async {
      try {
        final loading = _ads.load(MonetizationConfig.interstitialId);
        // Timeout does not cancel the native load; dispose any late result.
        final ad = await loading
            .then((ad) {
              if (expired || generation != _adGeneration || _disposed) {
                ad.dispose();
              }
              return ad;
            })
            .timeout(_serviceTimeout);
        if (generation != _adGeneration || _disposed) return;
        if (!_adsMayRun) {
          ad.dispose();
          return;
        }
        _interstitial = ad;
        _adLoadedAt = DateTime.now().toUtc();
      } on Object {
        // Loading is opportunistic. No wait/error screen is added to gameplay.
      } finally {
        expired = true;
        if (generation == _adGeneration) _adLoading = false;
      }
    }());
  }

  bool get rewardedConfigured => _rewardedEnabledOverride ?? MonetizationConfig.rewardedConfigured;

  /// True when an opt-in video is loaded and may be offered right now.
  bool get rewardedReady =>
      rewardedConfigured && _adsMayRun && _rewarded != null && !_showingRewarded && !_showingAd;

  /// Loads an opt-in video in the background, e.g. when hints run low.
  /// Never blocks play; a failed load simply means no offer is shown.
  void prepareRewarded() {
    if (!rewardedConfigured || !_adsMayRun || _rewarded != null || _rewardedLoading || _showingRewarded) {
      return;
    }
    final now = DateTime.now().toUtc();
    if (_lastRewardedAttempt != null && now.difference(_lastRewardedAttempt!) < const Duration(seconds: 45)) {
      return;
    }
    _lastRewardedAttempt = now;
    _rewardedLoading = true;
    final generation = _adGeneration;
    var expired = false;
    unawaited(() async {
      try {
        final ad = await _ads
            .loadRewarded(MonetizationConfig.rewardedId)
            .then((ad) {
              if (expired || generation != _adGeneration || _disposed) ad.dispose();
              return ad;
            })
            .timeout(_serviceTimeout);
        if (generation != _adGeneration || _disposed) return;
        if (!_adsMayRun) {
          ad.dispose();
          return;
        }
        _rewarded = ad;
      } on Object {
        // Opportunistic: without a loaded video there is simply no offer.
      } finally {
        expired = true;
        if (generation == _adGeneration) _rewardedLoading = false;
        _notify();
      }
    }());
  }

  /// Shows the opt-in video. Completes true only when the platform reports
  /// that the reward was earned.
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (!rewardedReady || ad == null) return false;
    _rewarded = null;
    _showingRewarded = true;
    _notify();
    var earned = false;
    var recorded = false;
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    try {
      unawaited(
        ad
            .show(
              onShown: () {
                if (!recorded && !_disposed) {
                  recorded = true;
                  // Counts for spacing, so an interstitial never follows it.
                  _policy.recordAdShown(DateTime.now());
                  _persistPolicy();
                }
              },
              onReward: () => earned = true,
              onDismissed: finish,
              onFailed: finish,
            )
            .catchError((Object _) => finish()),
      );
      await Future.any([done.future, _closed.future]);
    } on Object {
      finish();
    }
    ad.dispose();
    _showingRewarded = false;
    _notify();
    return earned;
  }

  void _invalidateConsent() {
    _consentGeneration++;
    _consentAllowsAds = false;
    _pendingConsentForm?.dispose();
    _pendingConsentForm = null;
    _disposeLoadedAd();
  }

  void _requestConsentRefresh() {
    _consentRefreshRequested = true;
    unawaited(_refreshConsent());
  }

  Future<void> _refreshConsent() async {
    if (_disposed ||
        !_initialized ||
        !_foreground ||
        _consentInProgress ||
        _consentUiBusy ||
        !_adsConfigured ||
        _adsRemoved ||
        !_consentRefreshRequested) {
      return;
    }
    _consentRefreshRequested = false;
    _consentInProgress = true;
    _invalidateConsent();
    final generation = _consentGeneration;
    bool current() => !_disposed && generation == _consentGeneration;
    var loadExpired = false;
    try {
      await _consent.update().timeout(_serviceTimeout);
      if (!current()) return;
      final snapshot = await _consent.snapshot().timeout(_serviceTimeout);
      if (!current()) return;
      _privacyOptionsRequired = snapshot.privacyOptionsRequired;
      if (snapshot.requiresForm) {
        final form = await _consent
            .loadForm()
            .then((form) {
              if (loadExpired || !current()) form.dispose();
              return form;
            })
            .timeout(_serviceTimeout);
        if (!current()) return;
        _pendingConsentForm = form;
      } else {
        _consentAllowsAds = snapshot.canRequestAds;
      }
    } on Object {
      if (current()) _consentAllowsAds = false;
    } finally {
      loadExpired = true;
      _consentInProgress = false;
      _notify();
      if (!_disposed) {
        if (_consentRefreshRequested) {
          unawaited(_refreshConsent());
        } else {
          _presentPendingConsent();
          unawaited(_ensureAdsReady());
        }
      }
    }
  }

  bool get _canPresentPrivacy =>
      !_disposed &&
      _foreground &&
      !_showingAd &&
      !_showingRewarded &&
      !_nextInProgress &&
      !_purchasePending &&
      !_checkingOwnership &&
      !_consentUiBusy;

  void _presentPendingConsent() {
    if (!_canPresentPrivacy ||
        _consentInProgress ||
        _consentSurface != ConsentSurface.home) {
      return;
    }
    final form = _pendingConsentForm;
    if (form == null) return;
    _pendingConsentForm = null;
    _shownConsentForm = form;
    _consentUiBusy = true;
    _notify();
    final generation = _consentGeneration;
    unawaited(() async {
      try {
        // No timeout on someone reading a visible form. Disposal cancels waiting.
        await Future.any([form.show(), _closed.future]);
        if (_disposed || generation != _consentGeneration) return;
        await _readConsentAfterForm(generation);
      } on Object {
        if (generation == _consentGeneration) _consentAllowsAds = false;
      } finally {
        form.dispose();
        if (identical(_shownConsentForm, form)) _shownConsentForm = null;
        _consentUiBusy = false;
        _notify();
        unawaited(_ensureAdsReady());
      }
    }());
  }

  Future<void> _readConsentAfterForm(int generation) async {
    final snapshot = await _consent.snapshot().timeout(_serviceTimeout);
    if (_disposed || generation != _consentGeneration) return;
    _privacyOptionsRequired = snapshot.privacyOptionsRequired;
    _consentAllowsAds = !snapshot.requiresForm && snapshot.canRequestAds;
  }

  Future<void> _ensureAdsReady() async {
    if (_disposed ||
        !_foreground ||
        !_adsConfigured ||
        !_consentAllowsAds ||
        _consentInProgress ||
        _consentUiBusy ||
        _pendingConsentForm != null ||
        _adsRemoved) {
      return;
    }
    try {
      if (!_adsInitialized) {
        _adsInitialization ??= _ads
            .initialize()
            .timeout(_serviceTimeout)
            .then((_) {
              if (!_disposed) _adsInitialized = true;
            })
            .whenComplete(() => _adsInitialization = null);
        await _adsInitialization;
      }
      _preloadAd();
    } on Object {
      _consentAllowsAds = false;
    }
  }

  Future<void> showPrivacyOptions() async {
    if (!_privacyOptionsRequired ||
        !_canPresentPrivacy ||
        _consentInProgress ||
        _consentSurface == ConsentSurface.hidden ||
        !_adsConfigured) {
      return;
    }
    _invalidateConsent();
    final generation = _consentGeneration;
    _consentUiBusy = true;
    _notify();
    try {
      await Future.any([_consent.showPrivacyOptions(), _closed.future]);
      if (_disposed || generation != _consentGeneration) return;
      await _readConsentAfterForm(generation);
    } on Object {
      if (generation == _consentGeneration) {
        _consentAllowsAds = false;
        _statusMessage =
            'Privacy choices are unavailable. You can keep playing.';
      }
    } finally {
      _consentUiBusy = false;
      _notify();
      unawaited(_ensureAdsReady());
    }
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
    _presentPendingConsent();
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
        _ownershipUncertain = _unverifiedPurchases.isNotEmpty;
        _statusMessage = 'Ads removed. Thank you for supporting Tidy Tuck.';
        onPurchaseVerified?.call();
        if (purchase.pendingCompletePurchase) {
          try {
            await _store.complete(purchase);
          } on Object {
            // Store redelivery/manual restore retries acknowledgement.
            // The production verifier also acknowledges on the backend.
            _unverifiedPurchases[evidenceKey] = purchase;
            _ownershipUncertain = true;
            _statusMessage = 'Ads removed. Store confirmation will retry.';
          }
        }
      case VerificationStatus.revoked:
        // Old refunded evidence must not remove a valid replacement purchase.
        if (_lastEvidence == null || _lastEvidence?.serverData == evidenceKey) {
          _adsRemoved = false;
          _lastEvidence = null;
          _persistEvidence();
        }
        _unverifiedPurchases.remove(evidenceKey);
        _ownershipUncertain = _unverifiedPurchases.isNotEmpty;
        _statusMessage = _adsRemoved
            ? 'Your ad-free purchase is active.'
            : 'This purchase is no longer active.';
      case VerificationStatus.rejected:
        if (_lastEvidence?.serverData == evidenceKey) {
          _lastEvidence = null;
          _adsRemoved = false;
          _persistEvidence();
        }
        _unverifiedPurchases.remove(evidenceKey);
        _ownershipUncertain = _unverifiedPurchases.isNotEmpty;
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
    if (_disposed) return;
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _policy.observeActivity(DateTime.now());
      if (_billingConfigured && !_showingAd) {
        unawaited(
          _storeAvailable ? _restore(showFeedback: false) : _connectStore(),
        );
      }
      if (_consentRefreshRequested ||
          (!_consentAllowsAds &&
              _pendingConsentForm == null &&
              !_consentUiBusy)) {
        _requestConsentRefresh();
      }
      _presentPendingConsent();
      unawaited(_ensureAdsReady());
    } else {
      _disposeLoadedAd();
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
    _adGeneration++;
    _adLoading = false;
    _rewardedLoading = false;
    _rewarded?.dispose();
    _rewarded = null;
    _lastAdLoadAttempt = null;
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
    _invalidateConsent();
    _shownConsentForm?.dispose();
    _shownConsentForm = null;
    _finishAd?.call();
    if (!_closed.isCompleted) _closed.complete();
    WidgetsBinding.instance.removeObserver(this);
    _purchaseSubscription?.cancel();
    _disposeLoadedAd();
    final dismissed = _adDismissed;
    if (dismissed != null && !dismissed.isCompleted) dismissed.complete();
    super.dispose();
  }
}
