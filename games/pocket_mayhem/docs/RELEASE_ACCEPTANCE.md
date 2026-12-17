# Release acceptance — Pocket Mayhem

Working record, 17 December 2026. Local verification and store acceptance are
different evidence. A successful build is not permission to enable live sales.

## Combined ads and Remove Ads candidate 1.1.0 (7)

On 17 December the owner reported the first Android release live. The public [Pocket Mayhem listing](https://play.google.com/store/apps/details?id=com.mellowtock.games.pocketmayhem) showed Install in India and the US, published by MellowtockGames. It linked the studio website and privacy notice. Its launch description still advertised no ads or purchases, and its Data safety section showed no collection or sharing.

The signed update was built on 17 December using `bash tools/build_release.sh production`, with publisher interstitials and the deployed Mumbai verifier enabled. These are local files in `build/releases/production/`.

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `pocket-mayhem-production.aab` | 55,299,242 | `e6b92915e506bf3cfaca614f12f2d230a8762dbfe5e83305fa87210a5bab73f0` |
| `pocket-mayhem-production.apk` | 63,156,501 | `ab1424519ea7413c57e486387f418f8a86ad2781148051eb57043522f731ef5a` |

- Clean analyzer, **1,374 Flutter tests** and **19 Python configuration tests**. Regressions cover UMP's adult/minor distinction, all four choices and discarding a stale adult form after switching age. The child-directed ad request and G rating apply to every selected range.
- Signed APK, AAB, ZIP alignment and 16 KB ELF checks passed for 12 native libraries. The bundle's upload certificate matches the public +5 artifact. Package `com.mellowtock.games.pocketmayhem`, min API 24, target 36. The merged manifest includes billing and the publisher app ID. It omits Android advertising ID and AdServices permissions. Gradle resolved Google Mobile Ads 25.5.0, UMP 4.0.0 and Play Billing 8.0.0.
- On the dedicated API 36 emulator with 16,384-byte pages, installed the original +5 APK, played the tutorial, then upgraded directly to +7 without clearing it. Continue opened level 2. A fresh +7 install state then passed launch, background/resume, tutorial delivery, next puzzle, failed layout, retry and persistence after process restart. Reports are local under `artifacts/native-qa/production-1.1.0+7*`. The emulator has no Play Store.
- Before checkout, the public verifier passed its no-receipt probes (GET 405, empty JSON POST 400, no-store) and the Firestore ledger was empty.
- Later on 17 December the owner installed build 7 and completed Remove Ads checkout. A read-only check of the server ledger found one purchase for the production package and product, first granted at 16:21 IST, with `state=valid` and `ackPending=false`. The payment method and installation track are unconfirmed. Same-account restore, refund and revocation of a test order, on-device ad suppression, consent and a level-complete test ad still need device evidence.
- AdMob reported that it saved the store details and could not yet verify the app. The public India and US Play listings both linked to `mellowtock.web.app`. Its `/app-ads.txt` returned HTTP 200 as plain text with the exact AdMob DIRECT record over HTTPS and after the HTTP redirect. Its robots.txt allowed crawling. The AdMob crawl time and readiness approval are unconfirmed.
- The version-specific [privacy notice](https://mellowtock.web.app/privacy#mobile-ads) and public Play link were deployed to the studio's existing Firebase Hosting site. All seven checked URLs matched the built files, including privacy, terms and the seller declaration.
- No Play upload or production submission was made by the agent. Check the highest uploaded code in the restored Play Console. The exact owner steps and suggested store copy are in [NEXT_RELEASE.md](NEXT_RELEASE.md).

## Historical internal billing candidate 1.1.0+6

Built 14 December 2026 with `bash tools/build_release.sh billing-test`, configured
for the verified HTTPS service and Google Play product. Both ad flags are off.
This was the initial billing-only candidate for the internal track. The 11 December sample-ad bundle
also carries code 6. Play accepts only one distinct bundle for a version code.

| Local artifact under `build/releases/billing-test/` | Bytes | SHA-256 |
| --- | ---: | --- |
| `pocket-mayhem-billing-test.aab` | 55,284,381 | `59b43d1ce8628521b038fe0c6650c7ffc9104fb65023bcf23e0cba4288be38f1` |
| `pocket-mayhem-billing-test.apk` | 63,156,501 | `33353175a686a14ae536f1702b3131178c5c2a6c649feb46686e33465452f277` |

Both hashed files passed the package/merged-manifest, upload-certificate and
native packaging checks. The 12 packaged native libraries passed the release
alignment check. Seven native gameplay checks passed on the dedicated API 36,
16 KiB Android emulator. With Play Store unavailable, Settings showed Restore
purchases, opened the grown-up check on tap, and displayed no priced buy button.
Local evidence is in `artifacts/native-qa/billing-test-1.1.0+6/`. The ad-free
+5 AAB and APK still match their recorded hashes. Play-delivered checkout,
acknowledgement, restore and refund require an adult license tester. See the
[payment deployment record](../../../services/purchase_verifier/DEPLOYMENT.md).

## Next-update candidate 1.1.0+6 — local sample ads only

Built on 11 December at `2026-12-11T03:13:14.126007+00:00`, using
`bash tools/build_release.sh ad-test`. No Play upload or live monetization was
performed. The submitted ad-free +5 files below retain their original hashes.
The new build uses official Google sample IDs and disables purchases until the
product and verifier are ready. See [NEXT_RELEASE.md](NEXT_RELEASE.md).

| Artifact under `build/releases/ad-test/` | Bytes | SHA-256 |
| --- | --- | --- |
| `pocket-mayhem-ad-test.aab` | 55,300,648 | `7b9e5fd9568f604fd30bd7117850f7b6d5faf84f99c78339c4879772e08c40f3` |
| `pocket-mayhem-ad-test.apk` | 63,156,501 | `a67662905563137c9c0514eea0e0926156c0716a2986c25e341801398de496d2` |

- Clean analyzer; **1,373 Flutter tests**, **19 Python configuration tests**.
  New regressions cover stalled/retried store queries, abandoned late responses,
  and immediate cached-ad disposal during reconnect, purchase and restoration.
- Signed AAB/APK pass actual merged-manifest checks (package, API 36/minimum 24,
  removed advertising permissions), signatures, ZIP alignment and all 12
  packaged 64-bit native libraries' ELF LOAD alignment of at least 16 KiB.
- Installed the exact APK on `PocketMayhem_API36_16K`, API 36, 16,384-byte pages,
  serial `emulator-5580`. All seven gameplay smoke checks passed: launch,
  background/resume, actual tutorial delivery, next puzzle, wrong-layout failure,
  retry and progress after process restart. Choosing Under 13 also persisted
  across restart and appeared in Settings; purchases stayed hidden in this mode.
- **Upgrade:** played a win on the preserved +5 APK, then installed +6 with
  `adb install -r` and no intervening clear/uninstall. Android accepted the same
  signer; the win remained and Continue opened level 2. This exercises direct
  APK upgrade, not Play distribution or Play App Signing.
- A separate debug-only SDK probe recorded UMP success (`form=false`,
  `canRequestAds=true`, `privacyOptions=false`), child/G configuration and the
  official test interstitial's load/show/dismiss callbacks. The probe APK hash is
  `f2c2a1de0ece23d137d90c4da86eb7ea1cf3ca6c7718cb9c3b3dc0286e1fdd43`;
  it is **never a store artifact**. The normal signed game was reinstalled
  afterward. No publisher consent-message acceptance, natural gameplay quota-to-ad
  observation, live purchase or measured five-second dismissal guarantee is claimed.

Local ignored evidence: `artifacts/native-qa/ad-free-v5-upgrade-baseline/`,
`artifacts/native-qa/ad-test-v6-upgrade/`, `artifacts/native-qa/ad-test-v6/`, and
`artifacts/native-ad-probe/v6-report.json`. These files are not hosted downloads.
The remaining configured-ad, physical-phone and real-store checks are listed in
the next-update runbook. Once code 6 is uploaded, any different uploaded binary
must use a higher code.

## Ad-free release 1.0.0+5 — original production submission

**User-supplied Console evidence, 10 December 2026, after commit `3065c6e`:**
Production release **5 (1.0.0)** is **In review** for
`com.mellowtock.games.pocketmayhem`. The screenshot shows **178 countries/regions**,
**0 installs**, and a temporary package-based unreviewed name. This establishes
app/package creation, accepted bundle upload and current production review.
It does **not** establish public approval/availability, internal-track execution,
physical-device testing, the exact country list or individual declaration answers.
This record transcribes the owner's evidence; it is not an independent Console login.

The owner chose **MellowtockGames** as the exact public developer name and
**ages 6 and up** as the intended audience. The first public release has no ads
or purchases; cloud purchase verification and monetization acceptance are
intentionally deferred to a later update. The restored older account is selected.

- Package `com.mellowtock.games.pocketmayhem`, version name `1.0.0`, code `5`.
- **1,367 Flutter tests, 17 Python configuration tests**, and analyzer pass.
- The `ad-free` mode rejects either enabled ad flag or a purchase-verifier URL.
  UI tests verify that launch exposes no age/ad-privacy/purchase/restore controls,
  while Privacy policy, Terms and Support remain available. A controller test
  records zero ad, UMP or store gateway calls, including attempted gated actions.
- Signed AAB/APK pass actual manifest/configuration, signature, ZIP and 16 KiB
  ELF alignment checks for all 12 packaged 64-bit native libraries. The merged
  artifact still has no AD_ID or three Ad Services permissions; backup is disabled.
- The exact installed APK matches the build manifest. **All seven native checks
  pass** on `PocketMayhem_API36_16K`, API 36 and 16,384-byte pages: launch,
  background/resume, actual tutorial delivery, next puzzle, wrong-layout failure,
  retry and progress after process restart. Crash buffer is empty.
- Native Settings inspection also confirms monetization/age controls are absent
  and ordinary privacy/terms/support remain. Fresh unedited 1080×1920 home,
  planning and actual-delivery screenshots replace the store submission images.
- The [data review](AD_FREE_DATA_REVIEW.md) covers the exact artifact and native
  startup paths and supports **No required data collection/sharing** for this
  ad-free configuration. A runtime UID-counter check did not expose reliable
  byte totals, so no zero-traffic observation or packet-capture claim is made.

Canonical artifact-hash record, corresponding to local
`build/releases/ad-free/manifest.json` (built at `2026-12-10T07:16:50.540613+00:00`):

| Artifact | SHA-256 |
| --- | --- |
| `pocket-mayhem-ad-free.aab` | `377f567411ffe0c69bed5d8b07e5d7cd8be1d995d716b9ebb1ee94361fad55e4` |
| `pocket-mayhem-ad-free.apk` | `697b86713237cf4447476a935c36d67a98ccc25e68775c58682b6c98ddd45a4d` |

The Console screenshot identifies the accepted release by package/version; it
does not display its SHA-256. The table records the locally prepared and tested
submission artifacts. Preserve them and the manifest; do not rebuild or re-upload
version code 5 without a concrete need. Any changed upload must use **code 6 or
higher**, with fresh checks appropriate to the change. An unchanged bundle can be
selected from Play's artifact library when a track operation is actually needed.
Evidence is in ignored `artifacts/native-qa/ad-free-v5/` and the adjacent build
manifest. The dedicated emulator was stopped; unrelated devices were untouched.
No backend deployment, AdMob approval or paid product is needed for this release.
Play upload is accepted and Google's production review is in progress.
Physical-device and Play-installed gameplay acceptance remain unevidenced.

## Historical new-package preview 1.0.0+4

The owner's 2020/2021 personal Play account was restored on 10 December 2026.
Identity verification succeeded and account Policy status shows no issues. The
owner chose to leave the two older apps untouched. The newer account's draft
`com.mellowtock.pocketmayhem` also remains unchanged.

The selected new package is **`com.mellowtock.games.pocketmayhem`**. Android
applicationId/namespace, MainActivity path, concrete configurations, verifier
allowlist and native QA scripts agreed for +4. At that historical build step,
package availability still awaited an accepted upload; the +5 production-review
evidence above now confirms acceptance. Local builds alone cannot reserve a name.
The existing private upload key is reused. This is a separate Android app sandbox,
with no automatic transfer of the draft app's progress or purchases.

- Full Flutter suite rerun: **1,364 passed**; analyzer clean.
- **16 configuration tests** pass, including namespace/MainActivity mismatch
  checks. New preview and ad-test source preflights pass.
- Migrated backend: **26 unit/adapter/probe tests and 4 Firestore emulator tests**
  pass, including rejection of notifications for the previous package.
- Signed preview AAB/APK pass actual merged-manifest validation, signatures,
  APK ZIP alignment and 64-bit ELF LOAD alignment across 12 native libraries.
  AD_ID and the three AdServices permissions remain absent.
- The exact installed +4 preview APK matches the manifest hash and passes all
  seven native checks on `PocketMayhem_API36_16K`, API 36, 16,384-byte pages:
  launch, planning background/resume, real tutorial delivery, next puzzle,
  wrong-layout failure, retry and saved progress after process restart. Crash
  buffer is empty; home, puzzle and delivery screenshots were visually inspected.
- The +4 test-ad AAB/APK also pass merged-manifest, signature and alignment checks;
  their native sample-ad/family-flow results remain the earlier +3 evidence.

Exact new-package preview artifacts (local `build/releases/preview/`):

| Artifact | SHA-256 |
| --- | --- |
| `pocket-mayhem-preview.aab` | `1c81bd8f3a438e995a7c1e14ec5a243b04e337d359e5989067ab008c9bed6ad5` |
| `pocket-mayhem-preview.apk` | `f4d4e60ed9a7c2ceb7fd91da8a89e9dd8d55f608456dee506cd693def13c0ee8` |

This preview was superseded by the +5 ad-free launch candidate above. Its
separate files and test evidence remain available for provenance. The backend
was deferred when that preview was built. See the billing candidate above for subsequent work.

## Prior-version evidence retained

Before the identity-only migration, version 1.0.0+3 passed real browser controls
at 320 × 640, genuine wins on levels 1, 2 and 144 (only a progress fixture unlocks
144), native API 36 / 16 KiB gameplay/persistence, sample SDK UMP/load/show/dismiss,
and the normal test-ad game's local age persistence, restore-gate cancellation
and failure/retry. No live purchase or production ad approval was claimed.

Those unchanged gameplay/commerce paths retain their regression coverage, but
the prior results are not a substitute for installing the new package. Earlier
AAB/APK/manifests are preserved in `build/releases/legacy-package-v3/`; previous
native gameplay reports are in `artifacts/native-qa/legacy-package-v3/`.
Sample SDK reports are in `artifacts/native-ad-probe/`, family UI reports in
`artifacts/native-family-qa/`, browser evidence in `artifacts/controls-qa/`.
These are local ignored artifacts, not GitHub downloads.

The current website privacy update, Search Console metadata and app-ads.txt are
live. The restored Play account can request an association approved by the
existing Search Console owner. Website hosting does not need to move accounts.

## Audience and advertising

The owner explicitly selected **ages 6 and up, including children and families**.
The advertising controls below apply only to later enabled builds. All ad requests
use child age treatment and a G maximum content rating, including older age bands.
UMP receives its separate under-age flag. No exact birthdays are collected. The
neutral age-band choice stays in device preferences; missing/invalid/declined
choices suppress ad requests. Do not add adult personalization as a side effect
of selecting an older band.

Android removes AD_ID and the three AdServices permissions contributed by the ads
SDK; release validation examines the merged manifest. This does not prove that
all other SDK data collection is absent. The app still includes the native SDK.
The privacy policy and Data safety form describe verified actual use. The
[ad-free audit](AD_FREE_DATA_REVIEW.md) records why the current inactive startup
path supports no app collection/sharing; enabled builds require a fresh review.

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
| Ad-free launch | `bash tools/build_release.sh ad-free` | Disabled | Disabled |
| Preview | `bash tools/build_release.sh preview` | Disabled | Disabled |
| Ad test | `bash tools/build_release.sh ad-test` | Official sample units only | Disabled |
| Billing test | `bash tools/build_release.sh billing-test` | Disabled | Real Play flow against configured verifier |
| Combined monetization test | `bash tools/build_release.sh monetization-test` | Official sample units only | Real Play flow against configured verifier |
| Production | `bash tools/build_release.sh production` | Real approved IDs | Real verified purchase |

Copy `config/android.billing-test.example.json` to ignored
`config/android.billing-test.json`, then supply the deployed HTTPS verifier.
For combined acceptance, copy `android.monetization-test.example.json` to
ignored `android.monetization-test.json` and supply the same real endpoint.
The placeholders deliberately fail validation. These test modes **do not make
purchases free**: the buyer must be an authorized Play license tester and the
backend must explicitly accept test purchases during the controlled test.

Outputs are copied to `build/releases/<mode>/`, with mode-labelled names and
SHA-256 hashes in `manifest.json`. These are local ignored artifacts, not GitHub
downloads. Preserve the exact submitted +5 AAB and its hash. A changed later
upload must use version code 6 or higher; do not run a rebuild merely to repeat
the already accepted upload.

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
| Launch settings | No age, advertising or purchase controls; ordinary privacy/terms/support remain accessible |

Record device/OS, puzzle ID, reproducible steps and result in
`docs/store/testing-feedback-template.csv`. Do not attach purchase receipts,
identity documents or children's personal information. No campaign-duration or
retention claim is supported until actual players provide that evidence.

## Later update: consent and ad acceptance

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

## Later update: store purchase acceptance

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

## Current external work and evidence gaps

For the first ad-free release:

- Monitor the Production review and handle actual Console findings; approval and
  public availability have not yet been shown.
- Physical-device and Play-delivered build acceptance remain quality checks with
  no recorded execution. Internal testing is not proved by the screenshot.
- The screenshot shows a count of 178 countries/regions, not the list or submitted
  listing/declaration answers. Intended ages 6+ groups, IARC questionnaire guidance,
  privacy and exact-build Data safety guidance remain in the handoff; do not
  transcribe them as verified Console selections without inspecting those forms.

Deferred to the monetized update:

- The verifier read the active product and order metadata on 14 December.
  Its receiver logged the owner's Play Console test notification. The next
  check is a Play-installed adult license-test purchase and acknowledgement.
- AdMob store linkage, readiness/seller verification and applicable messaging;
  Families creative/dismissal tests on real inventory.
- Actual purchase/refund/restore tests and updated privacy/Data safety/ads declarations.
