#!/bin/bash
# Build the real release variant; signing material remains outside Git.
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"
MODE="${1:-preview}"
case "$MODE" in
  preview|ad-free) DEFAULT_CONFIG=config/android.pending.json ;;
  ad-test) DEFAULT_CONFIG=config/android.ad-test.json ;;
  billing-test) DEFAULT_CONFIG=config/android.billing-test.json ;;
  monetization-test) DEFAULT_CONFIG=config/android.monetization-test.json ;;
  production) DEFAULT_CONFIG=config/production.json ;;
  *) echo 'Usage: bash tools/build_release.sh [preview|ad-free|ad-test|billing-test|monetization-test|production] [defines.json]' >&2; exit 2 ;;
esac
CONFIG="${2:-$DEFAULT_CONFIG}"
python3 tools/check_release_config.py --config "$CONFIG" --mode "$MODE" --source-only
if [[ ! -f android/key.properties ]]; then
  echo 'Restore Pocket Mayhem’s existing upload keystore and android/key.properties from your private backup before signing.' >&2
  exit 1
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
./gradlew bundleRelease assembleRelease -Ptarget="$PROJECT_DIR/lib/main.dart" -Ptarget-platform=android-arm,android-arm64,android-x64 -Pdart-defines="$DEFINES" --console=plain
cd "$PROJECT_DIR"
python3 tools/check_release_config.py --config "$CONFIG" --mode "$MODE" --native-artifact build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml
python3 tools/check_android_bundle.py build/app/outputs/bundle/release/app-release.aab --apk build/app/outputs/apk/release/app-release.apk
# Keep each build mode separate so a later test-ad build cannot silently replace
# the release someone intends to upload. Hashes identify the exact tested files.
python3 - "$MODE" "$CONFIG" <<'PY'
import hashlib, json, shutil, sys, xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path
mode, config_path = sys.argv[1:]
destination = Path('build/releases') / mode
destination.mkdir(parents=True, exist_ok=True)
manifest = ET.parse('build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml').getroot()
android = '{http://schemas.android.com/apk/res/android}'
metadata = {'mode': mode, 'builtAtUtc': datetime.now(timezone.utc).isoformat(),
            'package': manifest.get('package'), 'versionCode': manifest.get(android + 'versionCode'),
            'versionName': manifest.get(android + 'versionName'),
            'configSha256': hashlib.sha256(Path(config_path).read_bytes()).hexdigest(), 'artifacts': []}
for source in [Path('build/app/outputs/bundle/release/app-release.aab'), Path('build/app/outputs/apk/release/app-release.apk')]:
    target = destination / f'pocket-mayhem-{mode}{source.suffix}'
    shutil.copy2(source, target)
    metadata['artifacts'].append({'file': target.name, 'bytes': target.stat().st_size,
        'sha256': hashlib.sha256(target.read_bytes()).hexdigest()})
    print(target.resolve())
(destination / 'manifest.json').write_text(json.dumps(metadata, indent=2) + '\n')
print('Build-mode record:', (destination / 'manifest.json').resolve())
PY
