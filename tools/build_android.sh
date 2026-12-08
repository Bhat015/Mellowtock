#!/bin/bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"
flutter pub get
# Choose an installed supported JDK without changing the user's Flutter settings.
if [[ -z "${POCKET_MAYHEM_JAVA_HOME:-}" ]]; then
  POCKET_MAYHEM_JAVA_HOME="$(/usr/libexec/java_home -v 17)"
fi
export JAVA_HOME="$POCKET_MAYHEM_JAVA_HOME"
cd android
./gradlew assembleDebug --console=plain
