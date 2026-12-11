import unittest
import tempfile
from pathlib import Path
from unittest.mock import patch

from check_release_config import validate_defines, validate_android, PROHIBITED_PERMISSIONS, ROOT


class ReleaseConfigurationTests(unittest.TestCase):
    def setUp(self):
        # Synthetic, format-valid fixtures; these are not live account IDs.
        self.config = {
            "AD_AUDIENCE": "children_and_families",
            "ENABLE_PRODUCTION_ADS": True,
            "ENABLE_TEST_ADS": False,
            "ADMOB_ANDROID_APP_ID": "ca-app-pub-1234567890123456~1234567890",
            "ADMOB_ANDROID_INTERSTITIAL_ID": "ca-app-pub-1234567890123456/1234567890",
            "ANDROID_APPLICATION_ID": "com.mellowtock.games.pocketmayhem",
            "REMOVE_ADS_PRODUCT_ID": "remove_ads",
            "PURCHASE_VERIFICATION_URL": "https://billing.pocketmayhem.app/verify",
        }

    def test_valid_shape_is_accepted_without_claiming_endpoint_exists(self):
        self.assertEqual(validate_defines(self.config, "android"), [])

    def test_production_with_test_ad_mode_is_rejected(self):
        self.config["ENABLE_TEST_ADS"] = "true"
        self.assertTrue(any("ENABLE_TEST_ADS" in item for item in validate_defines(self.config, "android")))

    def test_unknown_audience_cannot_enable_production(self):
        for audience in [None, "adults", "", "families"]:
            with self.subTest(audience=audience):
                self.config["AD_AUDIENCE"] = audience
                self.assertTrue(any("AD_AUDIENCE" in error for error in validate_defines(self.config, "android")))

    def test_billing_test_requires_verifier_but_forbids_all_ads(self):
        self.config["ENABLE_PRODUCTION_ADS"] = False
        self.assertEqual(validate_defines(self.config, "android", "billing-test"), [])
        self.config["ENABLE_TEST_ADS"] = True
        self.assertTrue(validate_defines(self.config, "android", "billing-test"))
        self.config["ENABLE_TEST_ADS"] = False
        self.config["PURCHASE_VERIFICATION_URL"] = ""
        self.assertTrue(validate_defines(self.config, "android", "billing-test"))

    def test_preview_cannot_silently_enable_billing(self):
        self.config["ENABLE_PRODUCTION_ADS"] = False
        self.assertTrue(validate_defines(self.config, "android", "preview"))
        self.config["PURCHASE_VERIFICATION_URL"] = ""
        self.assertEqual(validate_defines(self.config, "android", "preview"), [])

    def test_combined_acceptance_requires_sample_ads_and_real_verifier(self):
        self.config.update(
            ENABLE_PRODUCTION_ADS=False, ENABLE_TEST_ADS=True,
            ADMOB_ANDROID_APP_ID="ca-app-pub-3940256099942544~3347511713",
            ADMOB_ANDROID_INTERSTITIAL_ID="ca-app-pub-3940256099942544/1033173712",
        )
        self.assertEqual(validate_defines(self.config, "android", "monetization-test"), [])
        for key, value in [
            ("ENABLE_PRODUCTION_ADS", True),
            ("ENABLE_TEST_ADS", False),
            ("ADMOB_ANDROID_APP_ID", "ca-app-pub-1234567890123456~1234567890"),
            ("ADMOB_ANDROID_INTERSTITIAL_ID", "ca-app-pub-1234567890123456/1234567890"),
            ("PURCHASE_VERIFICATION_URL", ""),
            ("PURCHASE_VERIFICATION_URL", "https://example.invalid/verify"),
        ]:
            with self.subTest(key=key, value=value):
                self.assertTrue(validate_defines(dict(self.config, **{key: value}), "android", "monetization-test"))

    def test_combined_acceptance_example_is_blocked_until_configured(self):
        import json
        example = json.loads((ROOT / "config/android.monetization-test.example.json").read_text())
        errors = validate_defines(example, "android", "monetization-test")
        self.assertEqual(len(errors), 1)
        self.assertIn("PURCHASE_VERIFICATION_URL", errors[0])

    def test_ad_free_release_rejects_ads_or_a_billing_endpoint(self):
        self.config.update(ENABLE_PRODUCTION_ADS=False, ENABLE_TEST_ADS=False,
                           PURCHASE_VERIFICATION_URL="")
        self.assertEqual(validate_defines(self.config, "android", "ad-free"), [])
        for key, value in [
            ("ENABLE_PRODUCTION_ADS", True),
            ("ENABLE_TEST_ADS", True),
            ("PURCHASE_VERIFICATION_URL", "https://billing.pocketmayhem.app/verify"),
        ]:
            with self.subTest(key=key):
                changed = dict(self.config, **{key: value})
                self.assertTrue(any(key in error for error in validate_defines(changed, "android", "ad-free")))

    def test_test_ads_cannot_use_real_ids_or_sell(self):
        self.config.update(ENABLE_PRODUCTION_ADS=False, ENABLE_TEST_ADS=True, PURCHASE_VERIFICATION_URL="")
        self.assertTrue(validate_defines(self.config, "android", "ad-test"))
        self.config.update(ADMOB_ANDROID_APP_ID="ca-app-pub-3940256099942544~3347511713",
                           ADMOB_ANDROID_INTERSTITIAL_ID="ca-app-pub-3940256099942544/1033173712")
        self.assertEqual(validate_defines(self.config, "android", "ad-test"), [])
        self.config["PURCHASE_VERIFICATION_URL"] = "https://billing.pocketmayhem.app/verify"
        self.assertTrue(validate_defines(self.config, "android", "ad-test"))

    def test_flags_must_be_explicit_json_booleans(self):
        for value in ["false", "true", 0, 1, None]:
            with self.subTest(value=value):
                self.config["ENABLE_TEST_ADS"] = value
                self.assertTrue(validate_defines(self.config, "android"))

    def test_android_package_cannot_contain_hyphens(self):
        self.config["ANDROID_APPLICATION_ID"] = "com.mellowtock.pocket-mayhem"
        self.assertTrue(validate_defines(self.config, "android"))

    def test_source_check_catches_config_only_package_rename(self):
        self.assertEqual(validate_android(self.config, None), [])
        self.config["ANDROID_APPLICATION_ID"] = "com.mellowtock.pocketmayhem"
        self.assertTrue(any("applicationId" in error for error in validate_android(self.config, None)))

    def test_source_check_catches_incomplete_activity_namespace_migration(self):
        activity_path = Path("android/app/src/main/kotlin/com/mellowtock/games/pocketmayhem/MainActivity.kt")
        gradle_path = Path("android/app/build.gradle.kts")
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for relative in [Path("android/app/src/main/AndroidManifest.xml"), gradle_path, activity_path]:
                (root / relative).parent.mkdir(parents=True, exist_ok=True)
                (root / relative).write_text((ROOT / relative).read_text())
            with patch("check_release_config.ROOT", root):
                self.assertEqual(validate_android(self.config, None), [])
                original = (root / gradle_path).read_text()
                (root / gradle_path).write_text(original.replace(
                    'namespace = "com.mellowtock.games.pocketmayhem"',
                    'namespace = "com.mellowtock.pocketmayhem"',
                ))
                self.assertTrue(any("namespace" in error for error in validate_android(self.config, None)))
                (root / gradle_path).write_text(original)
                (root / activity_path).write_text("package com.mellowtock.pocketmayhem\n")
                self.assertTrue(any("MainActivity" in error for error in validate_android(self.config, None)))
                (root / activity_path).unlink()
                self.assertTrue(any("MainActivity" in error for error in validate_android(self.config, None)))

    def test_native_manifest_rejects_reintroduced_ad_identifiers(self):
        template = '''<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.mellowtock.games.pocketmayhem">
          <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="36" />
          {permission}
          <application android:allowBackup="false">
            <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-1234567890123456~1234567890" />
            <meta-data android:name="com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT" android:value="true" />
          </application></manifest>'''
        with tempfile.TemporaryDirectory() as directory:
            manifest = Path(directory) / "AndroidManifest.xml"
            manifest.write_text(template.format(permission=""))
            self.assertEqual(validate_android(self.config, manifest), [])
            for tag in ["uses-permission", "uses-permission-sdk-23", "uses-permission-sdk-m"]:
                for permission in PROHIBITED_PERMISSIONS:
                    with self.subTest(tag=tag, permission=permission):
                        manifest.write_text(template.format(permission=f'<{tag} android:name="{permission}" />'))
                        self.assertTrue(any(permission in error for error in validate_android(self.config, manifest)))

    def test_google_sample_ids_are_rejected_even_when_well_formed(self):
        self.config["ADMOB_ANDROID_APP_ID"] = "ca-app-pub-3940256099942544~3347511713"
        self.assertTrue(any("ADMOB_ANDROID_APP_ID" in item for item in validate_defines(self.config, "android")))

    def test_http_placeholder_and_embedded_password_endpoints_are_rejected(self):
        for endpoint in [
            "http://billing.pocketmayhem.app/verify",
            "https://example.com/verify",
            "https://example.invalid/verify",
            "https://localhost/verify",
            "https://user:password@billing.pocketmayhem.app/verify",
            "https://billing.pocketmayhem.app/verify?token=not-allowed",
            "https://billing.pocketmayhem.app/verify?",
            "https://billing.pocketmayhem.app/verify#",
            "https://@billing.pocketmayhem.app/verify",
            "https://billing.pocketmayhem.app:invalid/verify",
            "https://billing.pocketmayhem.app:99999/verify",
            "https://billing.pocketmayhem.app:0/verify",
        ]:
            with self.subTest(endpoint=endpoint):
                self.config["PURCHASE_VERIFICATION_URL"] = endpoint
                self.assertTrue(any("PURCHASE_VERIFICATION_URL" in item for item in validate_defines(self.config, "android")))

    def test_valid_explicit_https_ports_are_supported(self):
        for port in [443, 8443]:
            self.config["PURCHASE_VERIFICATION_URL"] = f"https://billing.pocketmayhem.app:{port}/verify"
            self.assertEqual(validate_defines(self.config, "android"), [])

    def test_debug_probe_exception_is_never_a_release_bypass(self):
        template = '''<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.mellowtock.games.pocketmayhem">
          <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="36" />
          <application android:allowBackup="false" android:debuggable="true">
            <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-3940256099942544~3347511713" />
            <meta-data android:name="com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT" android:value="true" />
          </application></manifest>'''
        self.config["ADMOB_ANDROID_APP_ID"] = "ca-app-pub-3940256099942544~3347511713"
        with tempfile.TemporaryDirectory() as directory:
            manifest = Path(directory) / "AndroidManifest.xml"
            manifest.write_text(template)
            self.assertEqual(validate_android(self.config, manifest, "ad-test", diagnostic_probe=True), [])
            self.assertTrue(validate_android(self.config, manifest, "production", diagnostic_probe=True))
            self.assertTrue(validate_android(self.config, None, "ad-test", diagnostic_probe=True))
            self.assertTrue(validate_android(self.config, manifest, "ad-test"))
            manifest.write_text(template.replace('android:debuggable="true"', 'android:debuggable="false"'))
            self.assertTrue(validate_android(self.config, manifest, "ad-test", diagnostic_probe=True))

    def test_android_configuration_cannot_accidentally_approve_ios(self):
        self.assertTrue(any("ADMOB_IOS_APP_ID" in item for item in validate_defines(self.config, "ios")))


if __name__ == "__main__":
    unittest.main()
