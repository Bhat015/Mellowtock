#!/bin/bash
# Developer-only APK: real SDK callbacks with Google's official sample ads.
# The normal release helper always builds lib/main.dart, never this entrypoint.
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$PROJECT_DIR"
CONFIG=config/android.ad-test.json
python3 tools/check_release_config.py --config "$CONFIG" --mode ad-test --source-only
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
DEFINES="$(python3 - "$CONFIG" <<'PY'
import base64,json,sys
config=json.load(open(sys.argv[1]))
print(','.join(base64.b64encode(f'{k}={str(v).lower() if isinstance(v,bool) else v}'.encode()).decode() for k,v in config.items()))
PY
)"
cd android
./gradlew assembleDebug -Ptarget="$PROJECT_DIR/tools/qa/ad_probe.dart" -Ptarget-platform=android-arm64 -Pdart-defines="$DEFINES" --console=plain
cd "$PROJECT_DIR"
python3 tools/check_release_config.py --config "$CONFIG" --mode ad-test --diagnostic-probe --native-artifact build/app/intermediates/merged_manifests/debug/processDebugManifest/AndroidManifest.xml
mkdir -p artifacts/native-ad-probe
cp build/app/outputs/apk/debug/app-debug.apk artifacts/native-ad-probe/NOT-FOR-STORE-ad-probe.apk
printf '%s\n' "$PROJECT_DIR/artifacts/native-ad-probe/NOT-FOR-STORE-ad-probe.apk"
