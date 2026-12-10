# Pocket Mayhem — implementation status

Development snapshot for **1.0.0+3**. The complete game content and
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
| Monetization | Conservative interstitials, consent/ad adapters, local age choice, universal child ad treatment, grown-up purchase check, store purchase/restore client and verified-ownership gating; no banners |
| Server | Android Play verification, durable acknowledgement/recovery, refund handling, rate limits and server-only Firestore storage; implemented locally, not deployed |

The daily catalog repeats after 30 entries. No endless generation, global leaderboard,
cloud save, player account, notifications, paid hints or energy system is present.
No campaign-duration claim has been established by player sessions.

## Verification evidence

The complete Flutter suite passes **1,364 tests**. Focused purchase transport
checks also pass after the final URL guard update, with no additional Flutter
test-count change. Coverage includes:

| Suite | Evidence |
| --- | --- |
| Physics/content | All 174 canonical routes, failing starts except tutorial 1, helper/circuit necessity, frame rates, new-route source perturbations, mastery conditions and legacy compatibility |
| Persistence/progression | Migration, corrupt data, worlds, daily dates/catalog changes, selected cosmetics and queued write recovery |
| UI/gestures | Real wins and failures, drag/swap/cancel, small phones and large text, all 144 campaign control layouts, final/daily ad exclusion, cosmetic rendering, midnight, lifecycle, age choice and grown-up purchase entry |
| Monetization | Ad eligibility/history, delayed consent surfaces, stale ad callbacks, unresolved/replacement ownership, restore failures, native billing result codes, malformed evidence and unsafe verifier URLs |
| Python configuration | 15 passing tests for preview/ad-test/billing-test/production modes, audience/permission requirements and native configuration validation |
| Purchase backend | 26 unit/adapter/probe + 4 emulator tests: refund ordering, duplicate/stale work, acknowledgement recovery through lookup outages/incomplete responses/process restarts, Firestore contention/rules and request limits |

The signed Android preview AAB/APK builds with JDK 17, package
`com.mellowtock.pocketmayhem`, version 1.0.0+3, minSdk 24 and targetSdk 36. The upload
key is private and outside Git. Signature checks, APK ZIP alignment, and 16 KiB
ELF LOAD alignment for all 12 packaged 64-bit native libraries pass for +3.
The preview has ads and sales disabled and is not an approved commercial release.
Its `build/releases/preview/manifest.json` records these exact artifacts:

| Artifact | SHA-256 |
| --- | --- |
| `pocket-mayhem-preview.aab` | `79b7841888b849265e7c035f5fdc32911087f3fd82e393e3198feaa734c12a4a` |
| `pocket-mayhem-preview.apk` | `1b202c787a78130761916ca66156115463e2d2141531e56024f6cd9b776b4af8` |

The dedicated API 34 emulator passes launch, actual tutorial delivery, next puzzle,
wrong-arrangement failure, retry and saved progress. Browser captures use the actual
Flutter UI and physics; capture metadata and provenance live in `docs/media/`.
Later-world capture fixtures unlock campaign progress only; they do not inject a
winning simulation or rendered board. Store graphics are in `docs/store/`.

The dedicated API 36 emulator reports `16384` from `getconf PAGESIZE`. The
installed +3 APK matches the hash above and passes launch, planning pause on
backgrounding with explicit resume, an actual tutorial delivery, the next
puzzle's wrong-layout failure, retry, and progress restoration after killing
and relaunching the app. No app crash-buffer record was observed during this
smoke run. This is emulator evidence, not physical-device performance profiling.

A separate SDK probe on API 36 also passes UMP initialization and an official
test interstitial's load/show/dismiss flow using child treatment and G content
rating. It uses Google's sample configuration; it does not establish the
publisher's production consent configuration or live ad readiness. The normal
game's separate ad-test build acceptance is not claimed by that probe.

The audience includes children and families. The age band is optional, coarse
and local; no birthday is requested or uploaded. Ad requests retain child
treatment for every age choice, with G-rated ad content and under-age UMP
treatment. Advertising-ID and Android Ad Services permissions are removed in
the source manifest and must remain absent in the merged artifact. A local
grown-up arithmetic check precedes purchases; it is not identity verification
or verifiable parental consent. Ordinary preview builds request neither ads
nor purchases. Native SDK presence still requires an actual disclosure review.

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
- Finalize the publishing account/package, complete the existing/new Play draft's
  product/test-track setup, deploy and authorize the purchase
  service, publish consent messages, link the store listing in AdMob, and verify
  real licensed purchases, restoration, refunds and ad/consent behavior.
- Complete Data safety, content rating, the account's required testing and store
  review. [The handoff guide](PLAY_CONSOLE_HANDOFF.md) contains the exact identity,
  listing copy and setup sequence.
- iOS native build/device checks, Apple store setup and Apple purchase verification.
  The shared Dart game is cross-platform; the current backend is Android-only.

A Play draft exists on the newly created account. The owner has also submitted
identity documents for an older 2020/2021 account whose profile/apps were removed
for verification; that review is pending. A fresh package on that account is an
option only after restoration and the final publishing decision. Current source
still uses the package above. Do not infer restored publishing access from the
presence of a Create app button or promise review approval.

AdMob payments were reported complete, high-engagement ads off, and the consent
message saved as a draft. No active commercial product, deployed verifier, live
billing acceptance or public game release is claimed. The
[purchase acceptance runbook](../../../services/purchase_verifier/ACCEPTANCE.md)
records the required real store tests and acknowledgement deadlines.
