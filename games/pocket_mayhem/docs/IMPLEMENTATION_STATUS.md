# Pocket Mayhem — implementation status

Snapshot: **11 December 2026**. Next-update source is **1.1.0+6**; the
ad-free **1.0.0+5** remains the submitted first release. The owner's screenshot supplied after commit `3065c6e` shows
Production **5 (1.0.0) — In review**, package `com.mellowtock.games.pocketmayhem`,
178 countries/regions and 0 installs. Upload acceptance and current review are
confirmed; public approval and availability are not. Physical-device and
Play-installed testing are not established by this screenshot.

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
| Server | Android Play verification, durable acknowledgement/recovery, refund handling, rate limits and server-only Firestore storage; deployed for internal billing tests ([payment record](../../../services/purchase_verifier/DEPLOYMENT.md)) |

The daily catalog repeats after 30 entries. No endless generation, global leaderboard,
cloud save, player account, notifications, paid hints or energy system is present.
No campaign-duration claim has been established by player sessions.

## Verification evidence

The complete Flutter suite passes **1,373 tests** after store recovery and
combined ads/purchase regression work. Analyzer, Python configuration and
backend/emulator checks also pass on 11 December. Coverage includes:

| Suite | Evidence |
| --- | --- |
| Physics/content | All 174 canonical routes, failing starts except tutorial 1, helper/circuit necessity, frame rates, new-route source perturbations, mastery conditions and legacy compatibility |
| Persistence/progression | Migration, corrupt data, worlds, daily dates/catalog changes, selected cosmetics and queued write recovery |
| UI/gestures | Real wins and failures, drag/swap/cancel, small phones and large text, all 144 campaign control layouts, final/daily ad exclusion, cosmetic rendering, midnight, lifecycle, age choice and grown-up purchase entry |
| Monetization | Ad eligibility/history, delayed consent surfaces, stale ad callbacks, unresolved/replacement ownership, restore failures, native billing result codes, malformed evidence and unsafe verifier URLs |
| Python configuration | 19 passing tests for ad-free/preview/ad-test/billing-test/monetization-test/production modes, audience/permission requirements and native configuration validation |
| Purchase backend | 31 unit/adapter/probe/configuration + 4 emulator tests: refund ordering, duplicate/stale work, acknowledgement recovery through lookup outages/incomplete responses/process restarts, Firestore contention/rules and request limits |

The signed Android ad-free AAB/APK builds with JDK 17, package
`com.mellowtock.games.pocketmayhem`, version 1.0.0+5, minSdk 24 and targetSdk 36. The upload
key is private and outside Git. Signature checks, APK ZIP alignment, and 16 KiB
ELF LOAD alignment for all 12 packaged 64-bit native libraries pass for +5.
The actual artifact's native configuration check also passes for the new package.
The launch candidate has ads and sales disabled. It hides unused age/advertising
and purchase controls; privacy/terms/support stay available. It is in production
review, not yet confirmed approved. [Release acceptance](RELEASE_ACCEPTANCE.md)
is the canonical artifact-hash and Console-evidence record, corresponding to
the local `build/releases/ad-free/manifest.json`. Preserve code 5 and its tested
binaries; any changed upload must use code 6 or higher.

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

The confirmed audience is ages 6 and up, including children and families. In future
advertising-enabled builds, the age band is optional, coarse
and local; no birthday is requested or uploaded. Ad requests retain child
treatment for every age choice, with G-rated ad content and under-age UMP
treatment. Advertising-ID and Android Ad Services permissions are removed in
the source manifest and must remain absent in the merged artifact. A local
grown-up arithmetic check precedes purchases; it is not identity verification
or verifiable parental consent. Ordinary preview builds request neither ads
nor purchases. The [ad-free data review](AD_FREE_DATA_REVIEW.md) traces the inactive native
startup and app call paths and supports no required data collection/sharing for
this exact build. Future enabled SDK paths require updated disclosures.

## Next update

Read [NEXT_RELEASE.md](NEXT_RELEASE.md) for the ordered cloud/store acceptance
work and current owner inputs. Store availability/product queries now time out
without freezing ownership recovery; Restore and foreground resume reconnect.
Reconnection suppresses ads before any asynchronous work. A purchase event
immediately disposes a cached ad before verification; valid restored ownership
suppresses ads/consent startup. Combined sample-ad plus real-Play acceptance has
its own validated build mode. No fake endpoint or ownership is used in builds.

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
- Monitor the submitted Production release in Publishing overview and respond to
  concrete review findings. Record approval/public availability only when observed.
- Physical-phone installation through Play and any internal-track execution are
  not yet evidenced. Retain these quality checks without claiming they occurred.
- For the later monetized update only: create the purchase product, deploy and
  authorize the verifier, configure consent, link the listing in AdMob, and
  verify real licensed purchases, restoration, refunds and ad/consent behavior.
- The screenshot does not expose the exact 178-country list, submitted Data safety,
  audience/IARC or other declaration answers. Preserve the intended answers and
  audited build scope in [the handoff guide](PLAY_CONSOLE_HANDOFF.md); inspect the
  actual forms before asserting their contents or making later changes.
- iOS native build/device checks, Apple store setup and Apple purchase verification.
  The shared Dart game is cross-platform; the current backend is Android-only.

The owner's older 2020/2021 Play account is now restored, confirmed by the
identity email and an unrestricted dashboard. The authorized route is a fresh
app there using `com.mellowtock.games.pocketmayhem`, with the ad-free client version +5.
The previous draft on the newly created account remains separate. The accepted
Production upload confirms this package is in use for the fresh app. It does not
inherit the old draft's purchases or local app storage. The screenshot's temporary
package-based unreviewed name is not evidence of a changed intended title or brand.
Account restoration and upload acceptance are not app-review approval.

AdMob payments were reported complete, high-engagement ads off, and the consent
message saved as a draft. No active commercial product, deployed verifier, live
billing acceptance or public game release is claimed. The
[purchase acceptance runbook](../../../services/purchase_verifier/ACCEPTANCE.md)
records the required real store tests and acknowledgement deadlines.
