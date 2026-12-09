# Pocket Mayhem — implementation status

Verified development snapshot: **9 December 2026**. The complete game content and
Android software are implemented. Store configuration, physical-device acceptance,
closed testing and public release remain separate steps.

## Implemented game inventory

| Area | Implemented |
| --- | --- |
| Campaign | 144 explicit puzzles, six worlds of 24; stable IDs 1–144 |
| Daily collection | 30 separate authored delivery remixes, IDs 1001–1030; offline UTC rotation and seven-day archive |
| Optional mastery | 60 Craft and 51 Remix goals, with distinct validated alternate arrangements; only relevant boards show them |
| Mechanics | Ramps, springs, fans, bounce pads, conveyor belts and lettered contact sensors driving latched shutters/linked fans |
| Timing | Visible relay delays; fixed 120Hz simulation independent of frame rate |
| Progression | Ordinary delivery unlocks the next board; 18 deliveries open the next world; incomplete mastery remains discoverable after campaign completion |
| Collection | Nine milestone-earned biscuit/trail styles; cosmetic only |
| Controls | Drag or tap-select/Spot, discrete rotation, undo, launch, immediate retry, pause, goals and free staged hints |
| Saves | Local wins, drafts, mastery, daily history, cosmetics and settings; migration, malformed-data recovery and failed-write retry |
| Presentation | Six painted environments, matching world postcards, mascot, effects, state-driven machinery, bundled fonts, original effects/music |
| Accessibility | Independent music/effects/haptics, reduced motion, system animation preference, tap alternatives, enlarged text and local font licences |
| Support | In-app privacy, terms, support and licence links |
| Monetization | Conservative interstitial controller, consent adapter, store purchase/restore client and verified-ownership gating |
| Server | Android Play verification, durable acknowledgement/recovery, refund handling, rate limits and server-only Firestore storage; implemented locally, not deployed |

The daily catalog repeats after 30 entries. No endless generation, global leaderboard,
cloud save, player account, notifications, paid hints or energy system is present.
No campaign-duration claim has been established by player sessions.

## Verification evidence

The complete Flutter suite passes **1,308 tests**, with a clean `flutter analyze`:

| Suite | Tests | Evidence |
| --- | ---: | --- |
| Physics/content | 1,221 | All 174 canonical routes, failing starts except tutorial 1, helper/circuit necessity, frame rates, new-route source perturbations, mastery conditions and legacy compatibility |
| Persistence/progression | 47 | Migration, corrupt data, worlds, daily dates/catalog changes, selected cosmetics and queued write recovery |
| UI/gestures | 23 | Real wins and failures, drag/swap/cancel, small phones and large text, all 144 campaign control layouts, final/daily ad exclusion, cosmetic rendering, midnight and lifecycle behavior |
| Monetization | 17 | Ad eligibility/history and purchase/restore/verification failures |
| Python configuration | 5 additional | Production configuration rejection and native configuration validation |
| Purchase backend | 19 unit + 3 emulator | Store response validation, refund ordering, duplicate/stale work, acknowledgement recovery, real Firestore contention/rules and request limits |

The signed Android AAB/APK build succeeds with JDK 17, package
`com.mellowtock.pocketmayhem`, version 1.0.0+2, minSdk 24 and targetSdk 36. The upload
key is private and outside Git. Signature checks, APK ZIP alignment, and 64-bit ELF
LOAD alignment on all packaged native libraries pass. This is a signed test build
with ads and sales disabled, not an approved commercial release.

The dedicated API 34 emulator passes launch, actual tutorial delivery, next puzzle,
wrong-arrangement failure, retry and saved progress. Browser captures use the actual
Flutter UI and physics; capture metadata and provenance live in `docs/media/`.
Later-world capture fixtures unlock campaign progress only; they do not inject a
winning simulation or rendered board. Store graphics are in `docs/store/`.

## Content and architecture decisions

The implemented registry is [`lib/game/levels.dart`](../lib/game/levels.dart),
backed by explicit compiled data and the original first 24 records. The
[authoring guide](../tools/content/README.md) and
[per-board quality ledger](../tools/content/QUALITY_LEDGER.md) record real puzzle
names, decisions, canonical durations and optional objectives.

The original domino/lever proposal was replaced deliberately with bounded contact
circuits, shutters and belts. There is one biscuit and one consistent kernel;
no articulated or many-body physics is claimed. Bowl success is a downward entry
through the open top with side clearance, followed by capture, rather than the
originally proposed settling simulation.

No-helper freefall rejection applies to new content. Preserved workshop level 16
can deliver through its fixed chute if **every** movable helper is removed; removal
is not a player control. Its starting arrangement fails and each single canonical
helper remains necessary. This exception preserves existing geometry/save
compatibility and is documented in the authoring guide.

Old prototype timing stars remain as compatibility data. They do not grant the new
Craft/Remix badges, and the current interface does not award mastery for hidden
timing or refusing a hint. Gameplay remains available offline and independently
of every commerce service.

## What remains outside completed development

- Physical Android playtesting: touch feel, readable cause/effect, difficulty,
  campaign duration, audio/haptics and sustained performance. Automated solution
  search is not human enjoyment or retention evidence.
- API 36 and 16 KiB runtime execution. Binary alignment passes; device behavior is a
  separate check.
- Create the Play app/product/test track, deploy and authorize the purchase
  service, publish consent messages, link the store listing in AdMob, and verify
  real licensed purchases, restoration, refunds and ad/consent behavior.
- Complete Data safety, content rating, the account's required testing and store
  review. [The handoff guide](PLAY_CONSOLE_HANDOFF.md) contains the exact identity,
  listing copy and setup sequence.
- iOS native build/device checks, Apple store setup and Apple purchase verification.
  The shared Dart game is cross-platform; the current backend is Android-only.

The owner confirms Play account verification and AdMob payments are complete,
high-engagement ads are off, and the consent message is saved as a draft. No Play
app, commercial product, deployed verifier or public game release is claimed.
