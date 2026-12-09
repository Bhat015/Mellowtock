# Store artwork

- `feature-graphic.png`: 1024×500 designed feature graphic, rendered from local
  typography and the shipped generated workshop key art. It is illustration,
  not a gameplay screenshot.
- `icon-512.png`: 512×512 icon rendered from the existing mascot icon source.
- `phone-home.png`, `phone-puzzle.png`, `phone-delivery.png`: actual 1080×1920
  Android API 34 emulator screenshots from signed preview 1.0.0+2, captured on
  9 December 2026. The tutorial result is a real simulation win. Screens retain
  Android system bars; no reconstructed game state or promotional overlays.
- Additional browser gameplay screenshots and a clip live in [`../media`](../media).
  Their provenance distinguishes browser footage from these Android captures.

Regenerate the graphic and icon with:

```sh
node tools/browser/create_store_assets.cjs
```

This uses the existing local Playwright/Chromium installation and self-hosted
fonts/art. No external image/font download occurs. Generated artwork provenance
and font licences are documented in [Art direction](../ART_DIRECTION.md).
The assets are prepared for later store setup; their presence does not mean the
app or listing has been submitted or approved.

## Reproduce the Android screenshots

Use only the dedicated `PocketMayhem_API34` emulator. After verifying its name,
set its display to 1080×1920 with `adb shell wm size 1080x1920`, install the signed
preview, and run `python3 tools/android_smoke.py --reset`. This clears only the
dedicated emulator's game progress. Copy the three `artifacts/screenshots/android-*`
PNGs to the corresponding `phone-*` names here, then restore display size with
`adb shell wm size reset`. The helper refuses other emulator names.

The feature graphic is RGB PNG; the 512px icon is RGBA PNG. Prepared screenshots
and graphics are local submission assets, not evidence of Play acceptance.

## Testing submission pack

- `short-description.txt`: ready-to-paste short description.
- `full-description-testing.txt`: current ad-free/sales-disabled test listing, under 4,000 characters. Replace its testing paragraph before a commercial launch.
- `release-notes-testing.txt`: locale-tagged notes for version 1.0.0+2.
- `tester-invitation.txt`: message template; replace the explicit opt-in-link placeholder after the closed track is available. Nothing has been sent to testers.
- `testing-feedback-template.csv`: empty issue log. Keep actual tester addresses and private reports outside the public repository.

The copy describes the actual preview. It does not certify the target-audience,
Advertising ID or Data safety declarations. The packaged native ad SDK and its
permissions still require disclosure review before closed-track submission.
Internal-only testing can start while that review and audience decisions finish.
