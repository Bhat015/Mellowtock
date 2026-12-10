#!/usr/bin/env python3
"""Validate an ad-free, preview, test, or monetized production build.

This is a local, read-only gate. It does not upload, sign, purchase, or contact
any service. Pass the SAME JSON file to Flutter --dart-define-from-file.
"""

from __future__ import annotations

import argparse
import json
import plistlib
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
ANDROID = "{http://schemas.android.com/apk/res/android}"
TEST_PUBLISHER = "3940256099942544"
MODES = ("preview", "ad-free", "ad-test", "billing-test", "production")
SAMPLE_APP_IDS = {
    "android": "ca-app-pub-3940256099942544~3347511713",
    "ios": "ca-app-pub-3940256099942544~1458002511",
}
PROHIBITED_PERMISSIONS = {
    "com.google.android.gms.permission.AD_ID",
    "android.permission.ACCESS_ADSERVICES_AD_ID",
    "android.permission.ACCESS_ADSERVICES_ATTRIBUTION",
    "android.permission.ACCESS_ADSERVICES_TOPICS",
}


def enabled(value: object) -> bool:
    return value is True or (isinstance(value, str) and value.lower() == "true")


def real_ad_id(value: object, separator: str) -> bool:
    return (
        isinstance(value, str)
        and re.fullmatch(r"ca-app-pub-\d{16}" + re.escape(separator) + r"\d{10}", value)
        is not None
        and TEST_PUBLISHER not in value
    )


def validate_defines(config: dict, platform: str, mode: str = "production") -> list[str]:
    errors: list[str] = []
    if mode not in MODES:
        return [f"Unknown build mode: {mode}"]
    expected_flags = {
        "ENABLE_PRODUCTION_ADS": mode == "production",
        "ENABLE_TEST_ADS": mode == "ad-test",
    }
    for key, expected in expected_flags.items():
        if config.get(key) is not expected:
            errors.append(f"{key} must be JSON {str(expected).lower()} in {mode} mode.")
    if config.get("AD_AUDIENCE") != "children_and_families":
        errors.append("AD_AUDIENCE must be children_and_families for this game's approved audience.")
    prefix = "ANDROID" if platform == "android" else "IOS"
    app_key = f"ADMOB_{prefix}_APP_ID"
    if mode == "production":
        for suffix, separator in [("APP_ID", "~"), ("INTERSTITIAL_ID", "/")]:
            key = f"ADMOB_{prefix}_{suffix}"
            if not real_ad_id(config.get(key), separator):
                errors.append(f"{key} must be a real AdMob ID, not a sample or placeholder.")
    elif mode == "ad-test":
        if config.get(app_key) != SAMPLE_APP_IDS[platform]:
            errors.append(f"{app_key} must be Google's sample app ID in ad-test mode.")
        unit = config.get(f"ADMOB_{prefix}_INTERSTITIAL_ID", "")
        sample_unit = ("ca-app-pub-3940256099942544/1033173712" if platform == "android"
                       else "ca-app-pub-3940256099942544/4411468910")
        if unit != sample_unit:
            errors.append("ad-test must record the official interstitial test unit used by the client.")
    elif not (real_ad_id(config.get(app_key), "~") or config.get(app_key) == SAMPLE_APP_IDS[platform]):
        errors.append(f"{app_key} must be a valid real or official sample app ID.")
    # Optional opt-in "watch an ad for hints". Off unless a mode with ads asks for it.
    rewarded = config.get("ENABLE_REWARDED_HINTS", False)
    if not isinstance(rewarded, bool):
        errors.append("ENABLE_REWARDED_HINTS must be JSON true or false.")
    elif rewarded:
        unit = config.get(f"ADMOB_{prefix}_REWARDED_ID", "")
        sample_rewarded = ("ca-app-pub-3940256099942544/5224354917" if platform == "android"
                           else "ca-app-pub-3940256099942544/1712485313")
        if mode == "ad-test":
            if unit != sample_rewarded:
                errors.append("ad-test must record the official rewarded test unit used by the client.")
        elif mode == "production":
            if not real_ad_id(unit, "/"):
                errors.append(f"ADMOB_{prefix}_REWARDED_ID must be a real AdMob ID when rewarded hints are on.")
        else:
            errors.append(f"ENABLE_REWARDED_HINTS must be false in {mode} mode; no ads run there.")
    product = config.get("REMOVE_ADS_PRODUCT_ID", "")
    if not isinstance(product, str) or re.fullmatch(r"[a-z0-9][a-z0-9._]{2,}", product) is None:
        errors.append("REMOVE_ADS_PRODUCT_ID must be the active store product ID.")
    endpoint = config.get("PURCHASE_VERIFICATION_URL", "")
    billing = mode in {"billing-test", "production"}
    try:
        uri = urlsplit(endpoint if isinstance(endpoint, str) else "")
        host = uri.hostname or ""
        # urlsplit defers malformed/out-of-range port validation until access.
        port = uri.port
        reserved = (
            host in {"localhost", "127.0.0.1", "::1"}
            or host.endswith((".test", ".invalid", ".localhost"))
            or any(host == name or host.endswith("." + name) for name in ["example.com", "example.net", "example.org"])
        )
        if billing and (uri.scheme != "https" or not host or "@" in uri.netloc
                        or "#" in endpoint or "?" in endpoint or reserved
                        or (port is not None and not 1 <= port <= 65535)):
            raise ValueError("not a production HTTPS endpoint")
        if not billing and endpoint:
            errors.append(f"PURCHASE_VERIFICATION_URL must be empty in {mode} mode; sales are disabled.")
    except (ValueError, TypeError):
        errors.append("PURCHASE_VERIFICATION_URL must be the real HTTPS verifier endpoint.")
    package_key = "ANDROID_APPLICATION_ID" if platform == "android" else "IOS_BUNDLE_ID"
    package = config.get(package_key, "")
    if (
        not isinstance(package, str)
        or re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*(?:\.[A-Za-z][A-Za-z0-9_]*)+", package) is None
        or package.startswith("com.example.")
    ):
        errors.append(f"{package_key} must match the permanent store application identity.")
    return errors


def android_metadata(root: ET.Element, key: str) -> str | None:
    app = root.find("application")
    if app is None:
        return None
    for metadata in app.findall("meta-data"):
        if metadata.get(ANDROID + "name") == key:
            return metadata.get(ANDROID + "value")
    return None


def validate_android(config: dict, artifact: Path | None, mode: str = "production", *, diagnostic_probe: bool = False) -> list[str]:
    errors: list[str] = []
    if diagnostic_probe and (mode != "ad-test" or artifact is None):
        errors.append("Diagnostic probe validation requires ad-test mode and a built native manifest.")
    source = ET.parse(ROOT / "android/app/src/main/AndroidManifest.xml").getroot()
    if android_metadata(source, "com.google.android.gms.ads.APPLICATION_ID") != "${admobAppId}":
        errors.append("Source Android manifest must use the admobAppId placeholder.")
    if android_metadata(source, "com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT") != "true":
        errors.append("Android measurement initialization must be delayed.")
    gradle = (ROOT / "android/app/build.gradle.kts").read_text()
    if "admobAppId" not in gradle or "ADMOB_ANDROID_APP_ID" not in gradle:
        errors.append("Gradle must wire admobAppId from the ADMOB_ANDROID_APP_ID define.")
    if re.search(r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)', gradle):
        errors.append("Release Gradle configuration still selects the debug signing key.")
    application_id = re.search(r'applicationId\s*=\s*"([^"]+)"', gradle)
    if not application_id or application_id.group(1) != config.get("ANDROID_APPLICATION_ID"):
        errors.append("Gradle applicationId differs from ANDROID_APPLICATION_ID; defines alone do not rename an app.")
    namespace = re.search(r'namespace\s*=\s*"([^"]+)"', gradle)
    if not namespace or not application_id or namespace.group(1) != application_id.group(1):
        errors.append("Gradle namespace must match this app's applicationId and relative MainActivity.")
    if namespace:
        activity = ROOT / "android/app/src/main/kotlin" / Path(*namespace.group(1).split(".")) / "MainActivity.kt"
        if not activity.is_file() or not re.search(
            r"^package\s+" + re.escape(namespace.group(1)) + r"\s*$",
            activity.read_text(), re.MULTILINE,
        ):
            errors.append("MainActivity Kotlin path and package must match the Android namespace.")
    if artifact is None:
        return errors
    root = ET.parse(artifact).getroot()
    native_id = android_metadata(root, "com.google.android.gms.ads.APPLICATION_ID")
    if native_id != config.get("ADMOB_ANDROID_APP_ID"):
        errors.append("Built Android manifest AdMob app ID differs from build defines.")
    if android_metadata(root, "com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT") != "true":
        errors.append("Built Android manifest does not delay measurement initialization.")
    if root.get("package") != config.get("ANDROID_APPLICATION_ID"):
        errors.append("Built Android package ID differs from ANDROID_APPLICATION_ID.")
    app = root.find("application")
    expected_debuggable = "true" if diagnostic_probe else "false"
    if app is None or app.get(ANDROID + "debuggable", "false") != expected_debuggable:
        errors.append("Diagnostic probe must be debuggable." if diagnostic_probe
                      else "Built Android application is missing or debuggable.")
    if app is None or app.get(ANDROID + "allowBackup") != "false":
        errors.append("Built Android application must disable automatic backup of local purchase evidence.")
    permissions = {item.get(ANDROID + "name") for item in root
                   if item.tag in {"uses-permission", "uses-permission-sdk-23", "uses-permission-sdk-m"}}
    for permission in sorted(permissions & PROHIBITED_PERMISSIONS):
        errors.append(f"Family build must not request {permission}.")
    sdk = root.find("uses-sdk")
    try:
        if sdk is None or int(sdk.get(ANDROID + "targetSdkVersion", "0")) < 36:
            errors.append("Built Android target SDK must be at least 36.")
        if sdk is None or int(sdk.get(ANDROID + "minSdkVersion", "0")) < 24:
            errors.append("Built Android minimum SDK must be at least 24 for this ads plugin.")
    except ValueError:
        errors.append("Built Android SDK values are not concrete numeric values.")
    return errors


def validate_ios(config: dict, artifact: Path | None, mode: str = "production") -> list[str]:
    errors: list[str] = []
    with (ROOT / "ios/Runner/Info.plist").open("rb") as handle:
        source = plistlib.load(handle)
    if source.get("GADDelayAppMeasurementInit") is not True:
        errors.append("iOS measurement initialization must be delayed.")
    if artifact is None:
        if source.get("GADApplicationIdentifier") != config.get("ADMOB_IOS_APP_ID"):
            errors.append("Configure the iOS plist with the real production AdMob app ID before archiving.")
        return errors
    with artifact.open("rb") as handle:
        native = plistlib.load(handle)
    native_id = native.get("GADApplicationIdentifier")
    if native_id != config.get("ADMOB_IOS_APP_ID"):
        errors.append("Built iOS Info.plist AdMob app ID differs from build defines.")
    if native.get("GADDelayAppMeasurementInit") is not True:
        errors.append("Built iOS Info.plist does not delay measurement initialization.")
    if native.get("CFBundleIdentifier") != config.get("IOS_BUNDLE_ID"):
        errors.append("Built iOS bundle ID differs from IOS_BUNDLE_ID.")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, required=True, help="The JSON passed to --dart-define-from-file.")
    parser.add_argument("--platform", choices=["android", "ios"], default="android")
    parser.add_argument("--mode", choices=MODES, default="production")
    parser.add_argument("--diagnostic-probe", action="store_true",
                        help="Validate a debug native probe, only with Android ad-test and a native artifact.")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--native-artifact", type=Path, help="Release merged AndroidManifest.xml or built iOS app Info.plist.")
    mode.add_argument("--source-only", action="store_true", help="Preflight only; does not validate a built app.")
    args = parser.parse_args()
    try:
        config = json.loads(args.config.read_text())
        if not isinstance(config, dict):
            raise ValueError("configuration must be a JSON object")
        errors = validate_defines(config, args.platform, args.mode)
        if args.platform == "android":
            errors.extend(validate_android(config, args.native_artifact, args.mode,
                                           diagnostic_probe=args.diagnostic_probe))
        else:
            if args.diagnostic_probe:
                errors.append("The diagnostic probe is Android-only.")
            errors.extend(validate_ios(config, args.native_artifact, args.mode))
    except (OSError, ValueError, ET.ParseError, plistlib.InvalidFileException) as error:
        print(f"Release configuration check failed: {error}", file=sys.stderr)
        return 2
    if errors:
        print("Release configuration blocked:", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1
    scope = ("Native diagnostic probe" if args.diagnostic_probe else
             "Source preflight" if args.source_only else "Native release configuration")
    print(f"{scope} checks passed. Store verification, signing-certificate inspection, purchase/consent device QA and 16 KiB checks remain separate.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
