# Pondchime progress

All dates use Asia/Kolkata. Record what actually happened separately from
the roadmap. Keep checks tied to their build or source and date.

## 18 December 2026

- **13:04 — Direction chosen.** Reviewed studio history, Android listings,
  player comments, motivation studies and the available toolchain. Picked
  the musical firefly loop. Proposed name and package have no store reservation.
- **13:05–13:08 — Initial asset set.** Generated original painted pond, Pip,
  Play icon and feature art using the built-in image tool. Synthesized ten
  local WAVs, checked pitch and headroom, included fonts with licenses.
  [Art, prompts and audio evidence](art/README.md). Device listening and
  final Play media review remain open.
- **13:08 — Plan.** Wrote the research decision, control and progression
  design, test hypotheses and ordered implementation and release gates.
- **13:08 — Release research.** Documented [release checks](RELEASE.md) and
  [later advertising](ADS.md). Verified icon and feature PNG metadata.
- **13:09–13:13 — Playable source.** Created the separate Flutter component,
  debug-only Android identity and browser preview. Connected touch, lily
  painting, Pip, notes, 36 ponds, daily variation, preferences, local song and
  draft saves. First browser build completed First Ripple and local storage
  contained its three pad indices. Browser media play requests resolved.
- **13:14–13:16 — Corrections and replay.** Initial debug APK assembled.
  The first layout audit found 226 winning shapes and four dead starting
  lilies. Revised three ponds, ran the [independent check](CONTENT.md)
  again and confirmed **235** shapes and a solution from every starting pad.
  Added alternate-route hints, three tempos, a Songbook concert and a daily
  rollover message. A 320 × 568 drag test exposed a moving board when prompts
  wrapped. Reserved consistent prompt and caption space. All ten interaction
  tests passed including a continuous drag through each of the 36 ponds.
- **13:17 — Listing.** Prepared [draft store copy, alt text and shot list](store/README.md).
- **13:17–13:18 — Preview checks.** Analyzer clean, 43 Flutter tests passed
  (14 game, 12 journal, 7 audio, 10 interaction/layout). Independent geometry
  audit passed. All ten synthesis checks passed. Fixed a Gradle fallback
  version of 1.0 by populating the ignored local properties from pubspec.
  Rebuilt and inspected the Android artifact below.
- **13:19–13:21 — Native and web.** On a verified dedicated emulator launched
  read-only, installed the debug package fresh. Observed home, tapped to win
  First Ripple, saw playback, muted, advanced to Reed Tip and picked one lily.
  After Home, force-stop of this package and relaunch, mute, first win and
  partial second route survived. Used two swipes and a tap to finish Reed Tip.
  Closed this temporary emulator. It was started without host audio.
- **13:21 — Browser retest.** First full run revealed an engine fallback
  request to Google Fonts. The [preview helper](../tools/build_preview.sh)
  now maps the web-only Roboto fallback family to the local DM Sans asset.
  After rebuilding, Playwright in Brave completed all 36 ponds, verified
  their routes and restored the 36 songs after reload with no external HTTP
  requests or page errors observed in that run. Other flows were outside the
  request check. The standard Flutter development server does not apply
  the preview helper. Browser results do not certify the Android release.
- **13:22–13:24 — Evidence.** Saved [Android and browser screenshots and a
  gameplay clip](media/README.md). Added a separate CI job for source, audio,
  geometry and preview checks. Local locked resolution also passed offline.
  No remote CI result is claimed here.

### Local Android artifact

| Field | Observed on 18 December 2026 |
| --- | --- |
| Mode | Flutter **0.1.0+1** debug, Gradle 8.14, process-local JDK 17, cached dependencies |
| File | `build/app/outputs/flutter-apk/app-debug.apk`, local and ignored |
| Size | 151,220,675 bytes |
| SHA-256 | `607b547f587143e4a79d29b65a4b15f2de39a3bc2d7c594c469f5c5dcfbf6b01` |
| Identity | `com.mellowtock.games.pondchime.debug`, minimum API 24, target 36 |
| Checks | aapt metadata, all ten WAVs and both WebP assets present, apksigner v2 verified, zipalign -c -P 16 4 passed. The debug manifest includes INTERNET and its private receiver permission. |
| Native session | `emulator-5574`, `PocketMayhem_API36_16K`, API 36, 16,384-byte pages. Recheck the actual serial and AVD before future runs. |

The build tools reported Gradle deprecations, an Android SDK XML version
warning and a web icon tree-shaking warning mentioning CupertinoIcons.
The visible controls use Material icons. Recheck toolchain warnings for the
release. The debug signature is unsuitable for store submission. No upload
key or signed store bundle has been created. The preview uses separate app
storage from the proposed release ID.

## Next milestone

Run [first-use and repeat-play sessions](DESIGN.md) and test the audio on
physical Android hardware. Verify TalkBack and touch on short landscape
windows, high text scale, modest devices, interruption, offline cold launch,
latency, memory, thermal behavior and real user reactions. Test the value of
a free-compose pond before extending scope. The Songbook concert is already
in the preview. Follow the [implementation plan](PLAN.md) for the rest.

No real player retention, physical-phone acceptance, Play registration or
upload, website publication, policy audit, purchase setup or ad delivery is
established. No existing store, cloud or other game configuration was changed.
