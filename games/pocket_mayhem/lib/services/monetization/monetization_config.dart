import 'package:flutter/foundation.dart';

/// All monetization is off in an ordinary local build.
/// Production enablement also needs native app IDs and store-side setup.
class MonetizationConfig {
  const MonetizationConfig();

  static const enableTestAds = bool.fromEnvironment('ENABLE_TEST_ADS');
  static const enableProductionAds = bool.fromEnvironment(
    'ENABLE_PRODUCTION_ADS',
  );
  static const adAudience = String.fromEnvironment('AD_AUDIENCE');
  static bool supportsAudience(String value) =>
      value == 'children_and_families';
  static const removeAdsProductId = String.fromEnvironment(
    'REMOVE_ADS_PRODUCT_ID',
  );
  static const verificationUrl = String.fromEnvironment(
    'PURCHASE_VERIFICATION_URL',
  );
  static const androidInterstitialId = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
  );
  static const iosInterstitialId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
  );
  static const androidAppId = String.fromEnvironment('ADMOB_ANDROID_APP_ID');
  static const iosAppId = String.fromEnvironment('ADMOB_IOS_APP_ID');

  static bool get supportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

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
        {'example.com', 'example.net', 'example.org'}.any(
          (reserved) => uri.host == reserved || uri.host.endsWith('.$reserved'),
        )) {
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
      supportedPlatform &&
      RegExp(r'^[a-z0-9][a-z0-9._]{2,}$').hasMatch(removeAdsProductId) &&
      verifierUri != null;

  static bool get productionAdsConfigured {
    final android = defaultTargetPlatform == TargetPlatform.android;
    final unit = android ? androidInterstitialId : iosInterstitialId;
    final app = android ? androidAppId : iosAppId;
    bool realId(String value, String separator) =>
        RegExp(
          '^ca-app-pub-[0-9]{16}${RegExp.escape(separator)}[0-9]{10}\$',
        ).hasMatch(value) &&
        !value.contains('3940256099942544');
    return supportedPlatform &&
        kReleaseMode &&
        enableProductionAds &&
        supportsAudience(adAudience) &&
        !enableTestAds &&
        billingConfigured &&
        realId(unit, '/') &&
        realId(app, '~');
  }

  static bool get adsConfigured =>
      supportedPlatform && (enableTestAds || productionAdsConfigured);

  static String get interstitialId {
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (enableTestAds) {
      return android
          ? 'ca-app-pub-3940256099942544/1033173712'
          : 'ca-app-pub-3940256099942544/4411468910';
    }
    return android ? androidInterstitialId : iosInterstitialId;
  }
}
