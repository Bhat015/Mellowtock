#!/bin/bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"
flutter pub get
# Flutter's generated local.properties is absent in a fresh clone. Configure
# only this checkout; never store local SDK paths in Git or global settings.
python3 tools/configure_android.py
# Choose an installed supported JDK without changing the user's Flutter settings.
if [[ -z "${POCKET_MAYHEM_JAVA_HOME:-}" ]]; then
  if [[ -x /usr/libexec/java_home ]]; then
    POCKET_MAYHEM_JAVA_HOME="$(/usr/libexec/java_home -v 17)"
  elif [[ -n "${JAVA_HOME:-}" ]]; then
    POCKET_MAYHEM_JAVA_HOME="$JAVA_HOME"
  else
    echo "Set POCKET_MAYHEM_JAVA_HOME to your installed JDK 17 directory." >&2
    exit 1
  fi
fi
export JAVA_HOME="$POCKET_MAYHEM_JAVA_HOME"
cd android
./gradlew assembleDebug --console=plain
