# Store artwork

- `feature-graphic.png`: 1024×500 designed feature graphic, rendered from local
  typography and the shipped generated workshop key art. It is illustration,
  not a gameplay screenshot.
- `icon-512.png`: 512×512 icon rendered from the existing mascot icon source.
- `phone-home.png`, `phone-puzzle.png`, `phone-delivery.png`: actual 1080×1920
  Android API 36 / 16 KiB emulator screenshots from signed ad-free 1.0.0+5,
  captured on 10 December 2026. The tutorial result is a real simulation win. Screens retain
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

Use only a dedicated Pocket Mayhem emulator after verifying its AVD name and
serial. Current captures use `PocketMayhem_API36_16K` on `emulator-5580`, whose
native screen is 1080×1920; no display override was needed. Install the signed
ad-free APK, then run:

```sh
python3 tools/android_smoke.py --serial emulator-5580 --reset --expect-api 36 --expect-page-size 16384 --output-dir artifacts/native-qa/ad-free-v5
```

This resets only the dedicated emulator's game progress. The runner refuses
unrecognized AVD names. Copy the run's direct home/planning/delivery screenshots
to their corresponding `phone-*` names here. Keep their build/hash provenance in
the evidence report. Always specify the serial for every adb command; do not use
an unrelated emulator or user's phone as a resettable capture device.

The feature graphic is RGB PNG; the 512px icon is RGBA PNG. Prepared screenshots
and graphics are local submission assets, not evidence of Play acceptance.

## Testing submission pack

- `short-description.txt`: ready-to-paste short description.
- `full-description-testing.txt`: current ad-free/sales-disabled test listing, under 4,000 characters. Replace its testing paragraph before a commercial launch.
- `release-notes-testing.txt`: locale-tagged notes for ad-free testing builds.
- `tester-invitation.txt`: message template; replace the explicit opt-in-link placeholder after the closed track is available. Nothing has been sent to testers.
- `testing-feedback-template.csv`: empty issue log. Keep actual tester addresses and private reports outside the public repository.

The copy describes the actual preview. It does not certify the target-audience,
Advertising ID or Data safety declarations. The packaged native ad SDK and its
permissions still require disclosure review before closed-track submission.
Internal-only testing can start while that review and audience decisions finish.

## Ad-free first public release

The owner chose an ad-free launch for ages 6 and up. Use
`full-description-launch.txt` and `release-notes-launch.txt` for the first public
release, together with the same `short-description.txt` and artwork above. The
copy says this release has no ads or purchases; it does not promise that every
future version will remain ad-free. Advertising and optional Remove Ads belong
to a later, separately tested update. Follow the
[restored-account handoff](../PLAY_CONSOLE_HANDOFF.md) for account setup, the new
package and exact launch bundle. Screenshot provenance above remains unchanged.
