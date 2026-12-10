# Pocket Mayhem — implementation status

Development snapshot for **1.0.0+5**, the ad-free first-release candidate. The complete game content and
Android software are implemented. Store configuration, physical-device acceptance,
store testing and public release remain separate steps.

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

The complete Flutter suite passes **1,367 tests** after the ad-free UI and
publisher-name changes. Python configuration and backend/emulator tests also pass against the
updated identity. Coverage includes:

| Suite | Evidence |
| --- | --- |
| Physics/content | All 174 canonical routes, failing starts except tutorial 1, helper/circuit necessity, frame rates, new-route source perturbations, mastery conditions and legacy compatibility |
| Persistence/progression | Migration, corrupt data, worlds, daily dates/catalog changes, selected cosmetics and queued write recovery |
| UI/gestures | Real wins and failures, drag/swap/cancel, small phones and large text, all 144 campaign control layouts, final/daily ad exclusion, cosmetic rendering, midnight, lifecycle, age choice and grown-up purchase entry |
| Monetization | Ad eligibility/history, delayed consent surfaces, stale ad callbacks, unresolved/replacement ownership, restore failures, native billing result codes, malformed evidence and unsafe verifier URLs |
| Python configuration | 17 passing tests for ad-free/preview/ad-test/billing-test/production modes, audience/permission requirements and native configuration validation |
| Purchase backend | 26 unit/adapter/probe + 4 emulator tests: refund ordering, duplicate/stale work, acknowledgement recovery through lookup outages/incomplete responses/process restarts, Firestore contention/rules and request limits |

The signed Android ad-free AAB/APK builds with JDK 17, package
`com.mellowtock.games.pocketmayhem`, version 1.0.0+5, minSdk 24 and targetSdk 36. The upload
key is private and outside Git. Signature checks, APK ZIP alignment, and 16 KiB
ELF LOAD alignment for all 12 packaged 64-bit native libraries pass for +5.
The actual artifact's native configuration check also passes for the new package.
The launch candidate has ads and sales disabled. It hides unused age/advertising
and purchase controls; privacy/terms/support stay available. It is not yet
approved by Google Play. Its `build/releases/ad-free/manifest.json` records:

| Artifact | SHA-256 |
| --- | --- |
| `pocket-mayhem-ad-free.aab` | `377f567411ffe0c69bed5d8b07e5d7cd8be1d995d716b9ebb1ee94361fad55e4` |
| `pocket-mayhem-ad-free.apk` | `697b86713237cf4447476a935c36d67a98ccc25e68775c58682b6c98ddd45a4d` |

The exact +5 ad-free APK passes seven native gameplay/persistence checks on the
dedicated API 36 emulator, which reports 16,384-byte pages. These cover launch,
planning pause on backgrounding with explicit resume, actual tutorial delivery,
the next puzzle, wrong-layout failure, retry and saved progress after process
restart. The installed package, version and APK hash match the release manifest.
The crash buffer is empty and the captured screens were visually inspected.
Native Settings also confirms hidden age/advertising/purchase controls with
Privacy policy, Terms and Support retained. Fresh +5 store screenshots are
1080×1920 direct device captures. Evidence is in `artifacts/native-qa/ad-free-v5/`.
This is emulator acceptance, not physical-device performance profiling.

Before the +4 migration, the dedicated API 34 emulator passed launch, actual
tutorial delivery, next puzzle, wrong-arrangement failure, retry and saved
progress. Prior-version browser captures use the actual
Flutter UI and physics; capture metadata and provenance live in `docs/media/`.
Later-world capture fixtures unlock campaign progress only; they do not inject a
winning simulation or rendered board. Store graphics are in `docs/store/`.

The dedicated API 36 emulator reports `16384` from `getconf PAGESIZE`. The
previous +3 APK passed launch, planning pause on
backgrounding with explicit resume, an actual tutorial delivery, the next
puzzle's wrong-layout failure, retry, and progress restoration after killing
and relaunching the app. No app crash-buffer record was observed during this
smoke run. This is prior-version emulator evidence, not +4 validation or
physical-device performance profiling.

A separate SDK probe run before the +4 migration also passed UMP initialization and an official
test interstitial's load/show/dismiss flow using child treatment and G content
rating. It uses Google's sample configuration; it does not establish the
publisher's production consent configuration or live ad readiness. The normal
game's separate ad-test build acceptance is not claimed by that probe.

The confirmed audience is ages 6 and up, including children and families. The age band is optional, coarse
and local; no birthday is requested or uploaded. Ad requests retain child
treatment for every age choice, with G-rated ad content and under-age UMP
treatment. Advertising-ID and Android Ad Services permissions are removed in
the source manifest and must remain absent in the merged artifact. A local
grown-up arithmetic check precedes purchases; it is not identity verification
or verifiable parental consent. Ordinary preview builds request neither ads
nor purchases. The [ad-free data review](AD_FREE_DATA_REVIEW.md) traces the inactive native
startup and app call paths and supports no required data collection/sharing for
this exact build. Future enabled SDK paths require updated disclosures.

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
- Confirm the selected package through its first accepted upload on the restored
  account and complete its internal track and ad-free launch setup.
- For the later monetized update only: create the purchase product, deploy and
  authorize the verifier, configure consent, link the listing in AdMob, and
  verify real licensed purchases, restoration, refunds and ad/consent behavior.
- Complete Data safety, content rating, the account's required testing and store
  review. [The handoff guide](PLAY_CONSOLE_HANDOFF.md) contains the exact identity,
  listing copy and setup sequence.
- iOS native build/device checks, Apple store setup and Apple purchase verification.
  The shared Dart game is cross-platform; the current backend is Android-only.

The owner's older 2020/2021 Play account is now restored, confirmed by the
identity email and an unrestricted dashboard. The authorized route is a fresh
app there using `com.mellowtock.games.pocketmayhem`, with the ad-free client version +5.
The previous draft on the newly created account remains separate. The first
accepted Play upload must confirm package availability; local configuration
does not reserve it. This fresh app does not inherit the old draft's purchases
or local app storage. Account restoration is not app-review approval.

AdMob payments were reported complete, high-engagement ads off, and the consent
message saved as a draft. No active commercial product, deployed verifier, live
billing acceptance or public game release is claimed. The
[purchase acceptance runbook](../../../services/purchase_verifier/ACCEPTANCE.md)
records the required real store tests and acknowledgement deadlines.
