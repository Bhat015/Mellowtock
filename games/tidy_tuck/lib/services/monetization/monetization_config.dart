import 'package:flutter/foundation.dart';

/// All monetization is off in an ordinary local build.
/// Production enablement also needs native app IDs and store-side setup.
/// Every value here is a public build define (`--dart-define`), never a secret.
class MonetizationConfig {
  const MonetizationConfig();

  static const enableTestAds = bool.fromEnvironment('ENABLE_TEST_ADS');
  static const enableProductionAds = bool.fromEnvironment('ENABLE_PRODUCTION_ADS');

  /// Optional, opt-in "watch a video for hints". Off unless asked for.
  static const enableRewardedHints = bool.fromEnvironment('ENABLE_REWARDED_HINTS');
  static const adAudience = String.fromEnvironment('AD_AUDIENCE');
  static bool supportsAudience(String value) => value == 'children_and_families';
  static const removeAdsProductId = String.fromEnvironment('REMOVE_ADS_PRODUCT_ID');
  static const verificationUrl = String.fromEnvironment('PURCHASE_VERIFICATION_URL');
  static const androidInterstitialId = String.fromEnvironment('ADMOB_ANDROID_INTERSTITIAL_ID');
  static const iosInterstitialId = String.fromEnvironment('ADMOB_IOS_INTERSTITIAL_ID');
  static const androidRewardedId = String.fromEnvironment('ADMOB_ANDROID_REWARDED_ID');
  static const iosRewardedId = String.fromEnvironment('ADMOB_IOS_REWARDED_ID');
  static const androidAppId = String.fromEnvironment('ADMOB_ANDROID_APP_ID');
  static const iosAppId = String.fromEnvironment('ADMOB_IOS_APP_ID');

  static bool get supportedPlatform =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Uri? get verifierUri => parseVerifierUri(verificationUrl);

  static Uri? parseVerifierUri(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        RegExp(r'^https://[^/?#]*@', caseSensitive: false).hasMatch(value) ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.authority.contains('@') ||
        uri.hasFragment ||
        uri.hasQuery ||
        {'localhost', '127.0.0.1', '::1'}.contains(uri.host) ||
        uri.host.endsWith('.invalid') ||
        uri.host.endsWith('.test') ||
        uri.host.endsWith('.localhost') ||
        {'example.com', 'example.net', 'example.org'}.any((r) => uri.host == r || uri.host.endsWith('.$r'))) {
      return null;
    }
    try {
      if (uri.port < 1 || uri.port > 65535) return null;
    } on FormatException {
      return null;
    }
    return uri;
  }

  static bool get billingConfigured =>
      supportedPlatform && RegExp(r'^[a-z0-9][a-z0-9._]{2,}$').hasMatch(removeAdsProductId) && verifierUri != null;

  static bool _realId(String value, String separator) =>
      RegExp('^ca-app-pub-[0-9]{16}${RegExp.escape(separator)}[0-9]{10}\$').hasMatch(value) &&
      !value.contains('3940256099942544');

  static bool get _android => defaultTargetPlatform == TargetPlatform.android;

  static bool get productionAdsConfigured {
    final unit = _android ? androidInterstitialId : iosInterstitialId;
    final app = _android ? androidAppId : iosAppId;
    return supportedPlatform &&
        kReleaseMode &&
        enableProductionAds &&
        supportsAudience(adAudience) &&
        !enableTestAds &&
        billingConfigured &&
        _realId(unit, '/') &&
        _realId(app, '~');
  }

  static bool get adsConfigured => supportedPlatform && (enableTestAds || productionAdsConfigured);

  static bool get rewardedConfigured {
    if (!adsConfigured || !enableRewardedHints) return false;
    if (enableTestAds) return true;
    return _realId(_android ? androidRewardedId : iosRewardedId, '/');
  }

  static String get interstitialId {
    if (enableTestAds) {
      return _android ? 'ca-app-pub-3940256099942544/1033173712' : 'ca-app-pub-3940256099942544/4411468910';
    }
    return _android ? androidInterstitialId : iosInterstitialId;
  }

  static String get rewardedId {
    if (enableTestAds) {
      return _android ? 'ca-app-pub-3940256099942544/5224354917' : 'ca-app-pub-3940256099942544/1712485313';
    }
    return _android ? androidRewardedId : iosRewardedId;
  }
}
