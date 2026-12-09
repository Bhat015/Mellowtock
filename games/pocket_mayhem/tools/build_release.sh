#!/bin/bash
# Build the real release variant; signing material remains outside Git.
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"
MODE="${1:-preview}"
CONFIG="${2:-config/android.pending.json}"
if [[ "$MODE" != preview && "$MODE" != production ]]; then
  echo 'Usage: bash tools/build_release.sh [preview|production] [defines.json]' >&2
  exit 2
fi
if [[ ! -f android/key.properties ]]; then
  echo 'Missing local upload key. Run python3 tools/create_upload_key.py first.' >&2
  exit 1
fi
if [[ "$MODE" == production ]]; then
  python3 tools/check_release_config.py --config "$CONFIG" --source-only
else
  python3 - "$CONFIG" <<'PY'
import json, sys
config = json.load(open(sys.argv[1]))
assert config.get('ENABLE_PRODUCTION_ADS') is False, 'Preview must disable production ads.'
assert config.get('ENABLE_TEST_ADS') is False, 'This preview does not request ads.'
assert not config.get('PURCHASE_VERIFICATION_URL'), 'Preview must disable sales.'
PY
fi
flutter pub get
python3 tools/configure_android.py
if [[ -z "${POCKET_MAYHEM_JAVA_HOME:-}" ]]; then
  if [[ -x /usr/libexec/java_home ]]; then
    POCKET_MAYHEM_JAVA_HOME="$(/usr/libexec/java_home -v 17)"
  else
    POCKET_MAYHEM_JAVA_HOME="${JAVA_HOME:?Set POCKET_MAYHEM_JAVA_HOME to JDK 17}"
  fi
fi
export JAVA_HOME="$POCKET_MAYHEM_JAVA_HOME"
# Gradle's Flutter task accepts base64 encoded defines. The JSON and native
# manifest consume the exact same values, without mutating global Flutter JDK.
DEFINES="$(python3 - "$CONFIG" <<'PY'
import base64,json,sys
config=json.load(open(sys.argv[1]))
print(','.join(base64.b64encode(f'{k}={str(v).lower() if isinstance(v,bool) else v}'.encode()).decode() for k,v in config.items()))
PY
)"
cd android
./gradlew bundleRelease assembleRelease -Ptarget-platform=android-arm,android-arm64,android-x64 -Pdart-defines="$DEFINES" --console=plain
cd "$PROJECT_DIR"
if [[ "$MODE" == production ]]; then
  python3 tools/check_release_config.py --config "$CONFIG" --native-artifact build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml
fi
python3 tools/check_android_bundle.py build/app/outputs/bundle/release/app-release.aab --apk build/app/outputs/apk/release/app-release.apk
printf '\nRelease outputs:\n%s\n%s\n' "$PROJECT_DIR/build/app/outputs/bundle/release/app-release.aab" "$PROJECT_DIR/build/app/outputs/apk/release/app-release.apk"
