#!/bin/bash
# Run from games/pondchime after flutter pub get.
set -eu
cd "$(dirname "$0")/../android"
if [[ -n "${PONDCHIME_JAVA_HOME:-}" ]]; then
  export JAVA_HOME="$PONDCHIME_JAVA_HOME"
elif [[ "$(uname -s)" == Darwin ]]; then
  export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
fi
"${JAVA_HOME:?Use JDK 17}/bin/java" -version 2>&1 | grep -q 'version "17\.' || {
  echo 'Set PONDCHIME_JAVA_HOME to JDK 17.' >&2
  exit 1
}
export PATH="$JAVA_HOME/bin:$PATH"
# Direct Gradle builds otherwise silently use Flutter's fallback version 1.0.
python3 - <<'PYTHON'
import os
import re
import shutil
from pathlib import Path

settings = Path("local.properties")
lines = settings.read_text().splitlines() if settings.exists() else []
version = re.search(r"^version:\s+([0-9.]+)\+(\d+)$", Path("../pubspec.yaml").read_text(), re.M)
if not version:
    raise SystemExit("Expected version: x.y.z+code in pubspec.yaml")
if not any(line.startswith("flutter.sdk=") for line in lines):
    lines.append(f"flutter.sdk={Path(shutil.which('flutter')).resolve().parents[1]}")
if not any(line.startswith("sdk.dir=") for line in lines):
    sdk = Path(os.getenv("ANDROID_HOME") or os.getenv("ANDROID_SDK_ROOT") or Path.home() / "Library/Android/sdk")
    if not sdk.is_dir():
        raise SystemExit("Set ANDROID_HOME to the Android SDK")
    lines.append(f"sdk.dir={sdk}")
lines = [line for line in lines if not line.startswith(("flutter.versionName=", "flutter.versionCode="))]
lines.extend([f"flutter.versionName={version[1]}", f"flutter.versionCode={version[2]}"])
settings.write_text("\n".join(lines) + "\n")
PYTHON
./gradlew --max-workers=2 :app:assembleDebug "$@"
