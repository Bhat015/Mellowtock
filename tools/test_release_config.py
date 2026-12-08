import unittest

from check_release_config import validate_defines


class ReleaseConfigurationTests(unittest.TestCase):
    def setUp(self):
        # Synthetic, format-valid fixtures; these are not live account IDs.
        self.config = {
            "ENABLE_PRODUCTION_ADS": True,
            "ENABLE_TEST_ADS": False,
            "ADMOB_ANDROID_APP_ID": "ca-app-pub-1234567890123456~1234567890",
            "ADMOB_ANDROID_INTERSTITIAL_ID": "ca-app-pub-1234567890123456/1234567890",
            "ANDROID_APPLICATION_ID": "com.pocketmayhem.pocket_mayhem",
            "REMOVE_ADS_PRODUCT_ID": "remove_ads",
            "PURCHASE_VERIFICATION_URL": "https://billing.pocketmayhem.app/verify",
        }

    def test_valid_shape_is_accepted_without_claiming_endpoint_exists(self):
        self.assertEqual(validate_defines(self.config, "android"), [])

    def test_production_with_test_ad_mode_is_rejected(self):
        self.config["ENABLE_TEST_ADS"] = "true"
        self.assertTrue(any("ENABLE_TEST_ADS" in item for item in validate_defines(self.config, "android")))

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
        ]:
            with self.subTest(endpoint=endpoint):
                self.config["PURCHASE_VERIFICATION_URL"] = endpoint
                self.assertTrue(any("PURCHASE_VERIFICATION_URL" in item for item in validate_defines(self.config, "android")))

    def test_android_configuration_cannot_accidentally_approve_ios(self):
        self.assertTrue(any("ADMOB_IOS_APP_ID" in item for item in validate_defines(self.config, "ios")))


if __name__ == "__main__":
    unittest.main()
