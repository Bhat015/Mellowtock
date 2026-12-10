# Tidy Tuck — Implementation status

Last updated: **10 December 2026**. This file records what is actually built
and how it was checked. [GAME_DESIGN.md](GAME_DESIGN.md) explains intent;
where they differ, this file wins.

## Built and verified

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
| Family-safe ads (child treatment, max G, no AD_ID), pacing, consent | Built, **off** in 1.0 | Release gate; manifest check; [MONETIZATION_PLAN.md](MONETIZATION_PLAN.md) |
| Opt-in rewarded hints | Built, **off** (Families 5-second rule) | `tools/android_ad_smoke.py` passed with Google sample ads on API 36 |
| Remove Ads purchase with server verification | Built, **off** (verifier for Tidy Tuck not deployed) | Shares Pocket Mayhem's tested client code |
| Android release: package, signing, 16 KB alignment, release gate | Done | [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md) |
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
- **Play Console**: nothing has been created or uploaded for Tidy Tuck yet.
  Follow [PLAY_CONSOLE_HANDOFF.md](PLAY_CONSOLE_HANDOFF.md).
- **Monetised build**: needs an AdMob app (after the store listing is live),
  the `tidy_tuck_remove_ads` product and a deployed verifier.

## Known limits

- The browser build is for previews and captures only. On the web, dialogs do
  not expose their semantics to the browser accessibility tree (Android does).
- Hints run the solver in a background isolate; on the largest boxes a hint
  can take up to about a second on a slow phone.
