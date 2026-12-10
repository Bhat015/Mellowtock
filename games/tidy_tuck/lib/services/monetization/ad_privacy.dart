import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Both controls are intentional: UMP does not forward its age flag to ads.
ConsentRequestParameters familyConsentParameters() =>
    ConsentRequestParameters(tagForUnderAgeOfConsent: true);

RequestConfiguration familyAdConfiguration() => RequestConfiguration(
  ageRestrictedTreatment: AgeRestrictedTreatment.child,
  maxAdContentRating: MaxAdContentRating.g,
);

class ConsentSnapshot {
  const ConsentSnapshot({
    required this.requiresForm,
    required this.canRequestAds,
    required this.privacyOptionsRequired,
  });
  final bool requiresForm;
  final bool canRequestAds;
  final bool privacyOptionsRequired;
}

abstract interface class PrivacyDialog {
  Future<void> show();
  void dispose();
}

abstract interface class ConsentGateway {
  Future<void> update();
  Future<ConsentSnapshot> snapshot();
  Future<PrivacyDialog> loadForm();
  Future<void> showPrivacyOptions();
}

/// Loading and showing are separate so a slow load cannot interrupt gameplay.
class GoogleConsentGateway implements ConsentGateway {
  @override
  Future<void> update() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      familyConsentParameters(),
      () {
        if (!done.isCompleted) done.complete();
      },
      (error) {
        if (!done.isCompleted) done.completeError(error);
      },
    );
    return done.future;
  }

  @override
  Future<ConsentSnapshot> snapshot() async {
    final information = ConsentInformation.instance;
    final status = await information.getConsentStatus();
    return ConsentSnapshot(
      requiresForm: status == ConsentStatus.required,
      canRequestAds:
          status != ConsentStatus.unknown && await information.canRequestAds(),
      privacyOptionsRequired:
          await information.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required,
    );
  }

  @override
  Future<PrivacyDialog> loadForm() async {
    if (!await ConsentInformation.instance.isConsentFormAvailable()) {
      throw StateError('Consent form is unavailable.');
    }
    final done = Completer<PrivacyDialog>();
    ConsentForm.loadConsentForm(
      (form) => done.complete(_GooglePrivacyDialog(form)),
      done.completeError,
    );
    return done.future;
  }

  @override
  Future<void> showPrivacyOptions() async {
    FormError? failure;
    await ConsentForm.showPrivacyOptionsForm((error) => failure = error);
    if (failure != null) throw failure!;
  }
}

class _GooglePrivacyDialog implements PrivacyDialog {
  _GooglePrivacyDialog(this._form);
  final ConsentForm _form;
  bool _disposed = false;

  @override
  Future<void> show() {
    final done = Completer<void>();
    _form.show((error) {
      if (done.isCompleted) return;
      if (error == null) {
        done.complete();
      } else {
        done.completeError(error);
      }
    });
    return done.future;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_form.dispose().catchError((Object _) {}));
  }
}

abstract interface class FullscreenAd {
  Future<void> show({
    required void Function() onShown,
    required void Function() onDismissed,
    required void Function() onFailed,
  });
  void dispose();
}

/// An opt-in video that grants a reward only when the platform confirms it.
abstract interface class RewardedVideo {
  Future<void> show({
    required void Function() onShown,
    required void Function() onReward,
    required void Function() onDismissed,
    required void Function() onFailed,
  });
  void dispose();
}

abstract interface class AdsGateway {
  Future<void> initialize();
  Future<FullscreenAd> load(String unitId);
  Future<RewardedVideo> loadRewarded(String unitId);
}

class GoogleAdsGateway implements AdsGateway {
  @override
  Future<void> initialize() async {
    // Configure before SDK initialization, not just before the first request.
    await MobileAds.instance.updateRequestConfiguration(
      familyAdConfiguration(),
    );
    await MobileAds.instance.initialize();
  }

  @override
  Future<FullscreenAd> load(String unitId) {
    final done = Completer<FullscreenAd>();
    unawaited(
      InterstitialAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (done.isCompleted) {
              unawaited(ad.dispose().catchError((Object _) {}));
            } else {
              done.complete(_GoogleFullscreenAd(ad));
            }
          },
          onAdFailedToLoad: (error) {
            if (!done.isCompleted) done.completeError(error);
          },
        ),
      ).catchError((Object error) {
        if (!done.isCompleted) done.completeError(error);
      }),
    );
    return done.future;
  }

  @override
  Future<RewardedVideo> loadRewarded(String unitId) {
    final done = Completer<RewardedVideo>();
    unawaited(
      RewardedAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (done.isCompleted) {
              unawaited(ad.dispose().catchError((Object _) {}));
            } else {
              done.complete(_GoogleRewardedVideo(ad));
            }
          },
          onAdFailedToLoad: (error) {
            if (!done.isCompleted) done.completeError(error);
          },
        ),
      ).catchError((Object error) {
        if (!done.isCompleted) done.completeError(error);
      }),
    );
    return done.future;
  }
}

class _GoogleRewardedVideo implements RewardedVideo {
  _GoogleRewardedVideo(this._ad);
  final RewardedAd _ad;
  bool _disposed = false;

  @override
  Future<void> show({
    required void Function() onShown,
    required void Function() onReward,
    required void Function() onDismissed,
    required void Function() onFailed,
  }) {
    _ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdShowedFullScreenContent: (_) => onShown(),
      onAdDismissedFullScreenContent: (_) => onDismissed(),
      onAdFailedToShowFullScreenContent: (_, _) => onFailed(),
    );
    return _ad.show(onUserEarnedReward: (_, _) => onReward());
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_ad.dispose().catchError((Object _) {}));
  }
}

class _GoogleFullscreenAd implements FullscreenAd {
  _GoogleFullscreenAd(this._ad);
  final InterstitialAd _ad;
  bool _disposed = false;

  @override
  Future<void> show({
    required void Function() onShown,
    required void Function() onDismissed,
    required void Function() onFailed,
  }) {
    _ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdShowedFullScreenContent: (_) => onShown(),
      onAdDismissedFullScreenContent: (_) => onDismissed(),
      onAdFailedToShowFullScreenContent: (_, _) => onFailed(),
    );
    return _ad.show();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_ad.dispose().catchError((Object _) {}));
  }
}
