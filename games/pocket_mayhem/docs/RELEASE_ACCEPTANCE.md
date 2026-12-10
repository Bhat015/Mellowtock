# Release acceptance — Pocket Mayhem

Working record, 10 December 2026. Local verification and store acceptance are
different evidence. A successful build is not permission to enable live sales.

## Verified in this pass

- Flutter analysis is clean; all 1,364 tests pass. The later narrow HTTP URL guard
  also passes its focused tests without changing that count.
- All 15 release-configuration tests pass. Preview/ad-test preflight succeeds;
  incomplete production and placeholder billing configurations are rejected.
- Purchase service: 26 unit/adapter/probe tests and 4 Firestore emulator cases.
- Real browser controls at 320 × 640 pass genuine wins on levels 1, 2 and 144
  with no JavaScript errors; level 144 uses only a progress-unlock fixture.
- Signed preview and official-test-ad builds of 1.0.0+3 pass AAB/APK signatures,
  APK ZIP alignment and 64-bit ELF LOAD alignment checks across each bundle's
  12 native libraries. Separate mode-labelled copies and manifests preserve both.
- `PocketMayhem_API36_16K` reports API 36 and a 16,384-byte page size. That exact
  installed preview passes launch, explicit resume after backgrounding, tutorial
  physical delivery, next puzzle, wrong-layout failure, retry and saved progress
  after a process restart. No game crash appears in its crash buffer.
- The separate updated diagnostic passes native UMP, child/G initialization,
  official sample-ad load, display and visible-X dismissal on the same emulator.
  It does not verify publisher message configuration or production creatives.
- The normal signed test-ad game also passes local age selection and persistence,
  retained game progress, cancellation of the restore grown-up check, and a real
  failed attempt followed by immediate retry. No forced ad appears in this bounded
  first-session path; no quota overrides or actual purchases were used.
- The website policy update is deployed at `mellowtock.web.app`; public routes,
  Search Console verification metadata and app-ads.txt remain accessible.

Exact preview artifacts (local `build/releases/preview/`):

| Artifact | SHA-256 |
| --- | --- |
| `pocket-mayhem-preview.aab` | `79b7841888b849265e7c035f5fdc32911087f3fd82e393e3198feaa734c12a4a` |
| `pocket-mayhem-preview.apk` | `1b202c787a78130761916ca66156115463e2d2141531e56024f6cd9b776b4af8` |

The installed APK hash matches the recorded preview. Local detailed reports are
`artifacts/native-qa/PocketMayhem_API36_16K/report.json`,
`artifacts/native-ad-probe/report-api36.json`,
`artifacts/native-family-qa/report.json` and `artifacts/controls-qa/`.
Reports and binaries are ignored local evidence, not hosted GitHub downloads.

## Account and package decision

The newer personal account is verified and holds the draft
`com.mellowtock.pocketmayhem`. The owner's 2020/2021 account is restricted pending
review of newly submitted identity documents. After it is restored, the selected
route is a fresh app with a new package, proposed
`com.mellowtock.games.pocketmayhem`, subject to availability. No transfer or deletion
is required for that route. The source package has **not** switched yet.

When switching, change Gradle applicationId/namespace and MainActivity, each build
configuration, the verifier's package allowlist, native QA scripts and release
documentation together. Configure the new Play app/product/API permissions and
AdMob store linkage. Rebuild and repeat native/purchase acceptance. Changing a
JSON define alone does not change the compiled package; the preflight rejects it.

## Audience and advertising

The owner explicitly selected **children and families included**. All ad requests
use child age treatment and a G maximum content rating, including older age bands.
UMP receives its separate under-age flag. No exact birthdays are collected. The
neutral age-band choice stays in device preferences; missing/invalid/declined
choices suppress ad requests. Do not add adult personalization as a side effect
of selecting an older band.

Android removes AD_ID and the three AdServices permissions contributed by the ads
SDK; release validation examines the merged manifest. This does not prove that
all other SDK data collection is absent. The app still includes the native SDK.
The privacy policy and Data safety form must describe its verified actual use.

No persistent banner is planned. Keep the existing interstitial protections:
first ten wins and ten active minutes protected; four new wins and five active
minutes between ads; two per session and four per rolling 24 hours. Daily puzzles,
replays, retries, failures, final exits and gameplay itself never trigger an ad.

The board and controls need the available phone space. AdMob's
[banner guidance](https://support.google.com/admob/answer/6128877?hl=en)
also discourages banners near interactive controls and continuously interactive
gameplay. Reconsider a separated workshop-menu placement only with player evidence;
no banner implementation or revenue forecast is part of this release.

Before commercial enablement, verify the selected exact SDK version in the
[Families SDK list](https://support.google.com/googleplay/android-developer/answer/12955712?hl=en)
and [Google Play SDK Index](https://play.google.com/sdks/details/com-google-android-gms-play-services-ads).
The list currently includes Google Mobile Ads 19.0.0 or later; this project resolves
25.5.0. Check its individual version status again at submission. No mediation
adapters are configured. Check actual creatives, clear dismissal within the
Families time limit, the G content filter, disabled high-engagement ads, AdMob
readiness and seller verification. Code settings alone do not certify compliance.

Official references: [Families policy](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en),
[Flutter age treatment](https://developers.google.com/admob/flutter/targeting),
[UMP under-age handling](https://developers.google.com/admob/flutter/privacy/gdpr).

## Build separation

Run from `games/pocket_mayhem`:

| Mode | Command | Ads | Store purchase |
| --- | --- | --- | --- |
| Preview | `bash tools/build_release.sh preview` | Disabled | Disabled |
| Ad test | `bash tools/build_release.sh ad-test` | Official sample units only | Disabled |
| Billing test | `bash tools/build_release.sh billing-test` | Disabled | Real Play flow against configured verifier |
| Production | `bash tools/build_release.sh production` | Real approved IDs | Real verified purchase |

Copy `config/android.billing-test.example.json` to ignored
`config/android.billing-test.json`, then supply the deployed HTTPS verifier.
The placeholder deliberately fails validation. Billing-test mode **does not make
purchases free**: the buyer must be an authorized Play license tester and the
backend must explicitly accept test purchases during the controlled test.

Outputs are copied to `build/releases/<mode>/`, with mode-labelled names and
SHA-256 hashes in `manifest.json`. These are local ignored artifacts, not GitHub
downloads. Preserve the exact tested AAB and its hash. Build version codes must
increase for later uploads of the same package.

`tools/qa/build_ad_probe.sh` makes a separate debug-only diagnostic APK under
`artifacts/native-ad-probe/`. It invokes the real SDK with official sample ads,
without game quota overrides or purchase entitlements. Never upload this probe.
Its evidence covers native SDK callbacks, not gameplay ad placement or a configured
publisher's consent message. The release helper explicitly targets `lib/main.dart`.

## Native gameplay and human acceptance

The dedicated native smoke runner checks real tutorial physics, next puzzle,
incorrect arrangement, retry and persistence. Only dedicated PocketMayhem AVDs
may have their test progress reset. Record API level, memory page size, build hash
and results; 16 KB ELF/ZIP alignment and actual 16 KB execution are separate checks.

Physical-phone work still needs a connected device and human play:

| Exercise | Pass condition |
| --- | --- |
| First launch and tutorial without explanation | Player discovers selection, rotation, launch, retry and hints |
| Small phone and largest supported font | Board, buttons, dialogs and text remain usable without clipped actions |
| Drag, cancel, swap and tap alternatives | Piece selection and placements agree; cancellation changes nothing |
| Background during motion, menus or help | Motion/audio stop appropriately; resume does not dismiss an open sheet or advance simulation |
| Offline launch, process kill and reopen | Local progress/drafts survive; unavailable commerce never blocks play |
| Later-world circuit puzzles | Sensors, shutters, delayed relays and required props have understandable visual cause/effect |
| Sustained play | Measure heat, frame pacing, battery impact and touch latency on a real phone |
| Family settings | Age choice is neutral; adult actions are guarded; privacy policy remains accessible |

Record device/OS, puzzle ID, reproducible steps and result in
`docs/store/testing-feedback-template.csv`. Do not attach purchase receipts,
identity documents or children's personal information. No campaign-duration or
retention claim is supported until actual players provide that evidence.

## Consent and ad acceptance

- No selected age range: no consent/ad requests; core game remains playable.
- Each range: identical child/G settings; no exact age leaves the device.
- Slow consent response while playing: no form over an active board.
- Background or navigation during form/ad load: stale work cannot present later.
- Privacy change: discard the old preloaded ad and only request under current state.
- Load failure/no fill/offline: Next continues immediately; no surprise deferred ad.
- Show failure: quota is not consumed; no ownership or navigation side effects.
- Actual shown ad: quota increments once; duplicate callbacks do not double-count.
- Purchase/restore unresolved: ads remain suppressed, including when offline.

Universal UMP under-age treatment is intended to avoid asking children for ad
personalization consent. A missing adult-style dialog is not itself a failure.
Record the native UMP status and test the configured publisher app; an official
sample-app probe cannot establish that the saved AdMob message is published.

## Store purchase acceptance

Complete the backend runbook, merchant setup, new app's permanent one-time product,
license testers and Play track before these checks. Use the **billing-test** build.

| Scenario | Required evidence |
| --- | --- |
| Licensed successful purchase | Google Play test-purchase label, localized price, authoritative valid verification and acknowledged state |
| Pending then approved; cancel; payment failure | No entitlement while pending/canceled/failed; clear recoverable feedback |
| Offline verifier or denied API permission | No false success, no premature completion; retry remains possible |
| Process killed after payment | Redelivery/restore recovers without a second charge |
| Server acknowledgement failure then API outage | Outstanding acknowledgement remains durable until recovery |
| Reinstall / second device, same Play account | Restore verifies purchase; local game progress is independently stored |
| Refund before first grant or after grant | RTDN plus authoritative lookup revokes; no stale re-grant |
| Notification received during disabled service | Retryable event is retained by Pub/Sub, subject to configured retention |
| Wrong product/package, malformed or duplicate evidence | No unintended entitlement; valid repeated restore stays idempotent |

License-test purchases can auto-refund after **three minutes** without
acknowledgement. The server's 15-minute reconciliation sweep alone cannot recover
within that window. Test immediate client Restore/retry and RTDN recovery and inspect
the real acknowledgement state. Never infer successful charging/refunding from a
unit test. See [Play Billing tests](https://developer.android.com/google/play/billing/test).

## External release inputs still required

- Restored publisher account and final new package registered in that account.
- Play merchant/product/API access and licensed testers for actual purchases.
- Confirmed Firebase Blaze billing, Firestore location and cost controls before
  creating Functions/Firestore/Scheduler/PubSub/Secret Manager resources. The
  existing Hosting deployment is separate; no purchase backend is deployed yet.
- AdMob store linkage, readiness/seller verification and applicable privacy-message
  configuration; check Families creative/dismissal behavior on real inventory.
- Exact age-group declarations based on the game's intended users, IARC questionnaire,
  native SDK data inventory, final privacy notice and Data safety answers.
- Physical-device and Play-delivered build acceptance; Google's review after submission.
