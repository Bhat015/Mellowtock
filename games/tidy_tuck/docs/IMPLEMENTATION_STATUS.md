# Tidy Tuck — Implementation status

Last updated: **11 December 2026**. This file records what is actually built
and how it was checked. [GAME_DESIGN.md](GAME_DESIGN.md) explains intent;
where they differ, this file wins.

## Source review after the first candidate

The review found and corrected hint-attempt restoration, stale asynchronous
hints, tray-only draft rotations, failed-save handling, gated policy links,
reduced-motion coaching and narrow-screen layouts. The source suite now passes
**58 Flutter tests**, **18 Python release checks** and `flutter analyze`.
See [the dated review](REVIEW_2026-12-11.md) for reproduction details and limits.
Current **1.0.1+2** is a signed ad-free patch. AAB/APK release checks pass:
target API 36, minSdk 24, signatures and 16 KiB alignment across 12 native
libraries. All nine native smoke checks pass on `PocketMayhem_API36_16K`,
`emulator-5580`, API 36, 16,384-byte pages. Direct installation over +1 retained
completed box 1 and its partial box 2 legacy draft. Home, teaching, restored-board
and completion screenshots were visually inspected during release verification.
The original `1.0.0+1`
artifacts remain archived in `build/releases/ad-free-v1/`; new output goes to
`build/releases/ad-free/`. Evidence is under local
`artifacts/native-qa/ad-free-1.0.1+2/` and `artifacts/native-qa/v2-upgrade/`.
Exact artifact and device results belong in [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md).

The owner reports testing/review. The exact Play Console track, uploaded version,
review status and public availability have not been confirmed in this record.
Do not repeat app creation based on the superseded 10 December setup status.

## Built and verified

Source/unit evidence below applies to the reviewed implementation. The +2 native
checks above cover the current patch; existing browser media and the sample-ad
probe retain their earlier provenance and do not establish live commerce readiness.

| Area | Status | Evidence |
| --- | --- | --- |
| Rules engine (fit, turn, pairs, compartments, upright, fixed items, odd shapes) | Done | `test/game/engine_test.dart` |
| Solver, generator, difficulty rating | Done | Engine tests; [LEVEL_REPORT.md](LEVEL_REPORT.md) |
| Campaign: 8 rooms × 20 boxes | Done | `assets/levels/campaign.json`; every stored solution re-played through the controller in tests |
| Daily Tuck (generated offline, local date, streak) | Done | Engine and progress tests; browser capture |
| Hints (keep correct work, evict blockers, tap the ghost to place) | Done | Controller tests; Android ad smoke test uses three hints |
| Hint economy (3 to start, +1 per 3 boxes up to 5, daily top-up to 3) | Done | Progress tests |
| Neat stars, room unlock at 14 boxes, two open boxes ahead | Done | Progress tests |
| Play screen: drag with lift, snap, ghosts, tap to turn, undo, tip out, tap-to-place | Done | Widget tests; Android smoke test (real touch drags) |
| Finish: bounce wave, lid, "Tucked!" stamp, Neat star, result panel | Done | Android and browser captures |
| Home, room shelf, settings, rule cards, first-box coach | Done | Widget tests; captures |
| Drafts survive app restart | Done | Android smoke test (force-stop, relaunch, "Continue") |
| 87 item sprites, Tuck in 4 poses, app icon | Done | `assets/`; [ART_DIRECTION.md](ART_DIRECTION.md) |
| Sound effects and music (synthesised) | Done | `tools/generate_audio.py`, `assets/audio/` |
| Accessibility labels, text scaling to 1.3×, reduced motion, colour + pattern | Done | Widget tests read the labels; uiautomator on Android reads the same labels |
| Ads adapters (child treatment, max G, no AD_ID), pacing, consent | Built, **off** in 1.0; mixed-audience age handling still required before public ads | Release gate; manifest check; [MONETIZATION_PLAN.md](MONETIZATION_PLAN.md) |
| Opt-in rewarded hints | Built, **off** (Families 5-second rule) | `tools/android_ad_smoke.py` passed with Google sample ads on API 36 |
| Remove Ads purchase with server verification | Built, **off** (verifier for Tidy Tuck not deployed) | Shares Pocket Mayhem's tested client code |
| Android release: package, signing, 16 KB alignment, release gate | +2 signed checks, nine API 36 / 16 KiB smoke checks and +1→+2 save-upgrade check passed | [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md) |
| Store listing text, feature graphic, screenshots | Prepared | [store/](store/README.md) |
| Website page and privacy policy | Live since 10 December 2026 | <https://mellowtock.web.app/games/tidy-tuck>; all six routes returned 200 over HTTPS after deployment |

## Not done or intentionally left out

- **iOS**: the Flutter iOS scaffold and icon exist, but nothing has been built
  or tested on iOS. Ads/consent need iOS app IDs and an App Store review.
- **Room postcards and tray styles** (an earlier design idea for finishing a
  room) are not built. Finishing a room shows a "Room done!" note and a full
  shelf instead.
- **Physical phone** testing has not been recorded; testing so far is on the
  dedicated Android emulators and in the browser build.
- **Play Console**: owner-reported testing/review, exact state unconfirmed.
  Check the existing app, track and uploaded version before following any setup
  step in [PLAY_CONSOLE_HANDOFF.md](PLAY_CONSOLE_HANDOFF.md). No public approval
  or Play-installed acceptance is claimed.
- **Monetised build**: needs an AdMob app (after the store listing is live),
  mixed-audience age screening and consent acceptance, the
  `tidy_tuck_remove_ads` product, a deployed verifier and real-store acceptance.
  Universal child-directed request flags do not waive age-screening requirements.

## Known limits

- The browser build is for previews and captures only. On the web, dialogs do
  not expose their semantics to the browser accessibility tree (Android does).
- Hints run the solver in a background isolate; on the largest boxes a hint
  can take up to about a second on a slow phone.
