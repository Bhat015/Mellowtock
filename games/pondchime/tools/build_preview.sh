#!/bin/bash
# Use the locally bundled renderer and fonts, including the engine fallback.
set -eu
cd "$(dirname "$0")/.."
flutter build web --release --no-pub --no-web-resources-cdn
python3 - <<'PY'
import json
from pathlib import Path

# Flutter 3.41's web engine fetches a fallback font from Google whenever
# the manifest lacks the family "Roboto". Map that fallback name to the
# existing DM Sans asset only in this preview. No font files are modified.
path = Path('build/web/assets/FontManifest.json')
fonts = json.loads(path.read_text())
if not any(f['family'] == 'Roboto' for f in fonts):
    local = next(f for f in fonts if f['family'] == 'DM Sans')
    fonts.append({**local, 'family': 'Roboto'})
    path.write_text(json.dumps(fonts, separators=(',', ':')))
PY
