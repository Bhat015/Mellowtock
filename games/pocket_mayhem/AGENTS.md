# Pocket Mayhem working context

The owner chose Pocket Mayhem under MellowtockGames and authorized end-to-end
implementation, design, tests, commits/push and Firebase website deployment.
The first public release remains ad-free on the restored older publisher account.
The owner authorized preparation of the advertising and Remove Ads update. The signed 1.1.0 (7) production configuration is ready for Play internal testing. The verifier is deployed with Play read access. See the [release checklist](docs/NEXT_RELEASE.md) for the remaining store checks and exact artifact. iOS is a separate native release.

Read README.md and docs/IMPLEMENTATION_STATUS.md first. Actual content is in
lib/game/levels.dart and generated_content.dart, with authoring sources and the
per-board QUALITY_LEDGER.md under tools/content/. The original design briefs are
historical intent; they are not a second runtime registry.

For a new session, also read ../../docs/PROJECT_HANDOFF.md and the current
docs/RELEASE_ACCEPTANCE.md record. docs/ARCHITECTURE.md maps code and required
checks by task; docs/PLAY_CONSOLE_HANDOFF.md separates current Console actions
from the historical setup checklist. Do not restart completed account/app setup.

## Current software

- 144 campaign levels in six worlds, 30 separate daily levels, 60 Craft and 51 Remix
 goals across 81 campaign boards. Preserve numeric IDs 1–144 and 1001–1030.
- One-biscuit 120Hz kernel with ramps, springs, fans, bounce pads, belts and explicit
 contact circuits/latched shutters. Do not improvise articulated/many-body physics.
- World unlocks at 18 completions, free hints/retries, seven-day daily archive,
 nine cosmetic biscuit/trail styles, original music/effects and local saves.
- Existing progress.v1 and drafts migrate without inventing mastery. Disk-write
 failures remain visible and retryable. No account/cloud-save/paid-currency system.
- Source/solution authoring checks do not establish human enjoyment or physical
 device performance. Do not claim an 8–12-hour duration without player evidence.

Run flutter analyze, flutter test and python3 tools/test_release_config.py. On 17 December, the analyzer, 1,374 Flutter tests and 19 configuration tests passed. See the purchase service's deployment record for its own test evidence.

Use installed tools. Notify the owner of substantial downloads/resource use.
Do not change global Flutter/JDK settings. tools/build_android.sh and
build_release.sh use local JDK 17; release packaging uses the private upload key.
Signing material is under ~/.mellowtock/signing and ignored android/key.properties;
never commit it or print passwords. The current package remains
com.mellowtock.games.pocketmayhem. The public first release is 1.0.0 (5). Source is now 1.1.0 (7). The local signed combined bundle uses the same package and established upload key. Check the newest uploaded Play version code before uploading. Preserve exact artifact hashes in docs/RELEASE_ACCEPTANCE.md. The old unpublished prototype package
has its own Android sandbox; it cannot automatically share data with the new one.

The native smoke tool may clear data only on the dedicated PocketMayhem_API34
or PocketMayhem_API36_16K emulator. Do not reset other emulators, devices or user apps. Signed output lives
under ignored build/app/outputs; local artifacts are not GitHub downloads.

## Account and release state

The owner's 2020/2021 Play account is restored and account Policy status is clear.
The chosen route is a fresh app/package there, not a transfer. The newer account's
com.mellowtock.pocketmayhem draft remains untouched. Do not repair, delete or
unpublish the two older apps: the owner declined that work.
The public listing showed Pocket Mayhem by MellowtockGames with Install in India and the US on 17 December. AdMob payments are complete. The last owner report confirmed high-engagement ads off and a draft consent message. The owner confirmed AdMob seller verification on 18 December. Check app readiness and whether the consent message is published for Pocket Mayhem. The Remove Ads Buy option is active in 174 regions.

The owner confirmed ages 6 and up as the intended audience, including children
and families. Future advertising builds give every selected age band child
ad treatment and G content. UMP receives the under-age flag for under-18 choices. An adult can receive the applicable consent form. Skipping the choice suppresses ads. The raw range stays on the device. Preserve Android AD_ID/AdServices
permission removal, grown-up action checks, freely accessible privacy notice and
no persistent banner. These controls are not a claim of legal certification.
The publisher is an individual in India using MellowtockGames as a brand, not
an incorporated company. Support email: ganeshbhat051@gmail.com.
The verified website is https://mellowtock.web.app. Custom-domain purchase is
unconfirmed. The public app-ads.txt is already hosted at that origin.

AdMob's real public IDs and package/product choices are in
config/android.pending.json, with both ad flags false and no verifier endpoint.
The signed ad-free and preview helpers load this file explicitly; sales/ads
remain disabled. The ad-free mode hides age, ad-privacy and purchase controls.
The existing one-time product is `pocket_mayhem_remove_ads`. Read the
[payment deployment record](../../services/purchase_verifier/DEPLOYMENT.md) for
configuration, test results and the exact remaining Play tasks. Never grant from
a local flag or log purchase evidence.

Daily/final-campaign exits and replay completions cannot create ad opportunities.
Preserve the first 10-completion / 10-active-minute protection, 4-new-win/5-active-minute
spacing, 2/session and 4 per rolling 24 hours limits, consent/foreground/readiness gates and
suppression while ownership is unresolved. Retries remain immediate and free.

The signed +5 ad-free release submitted for review passes gameplay/persistence and launch UI checks
on API 36 with 16 KiB pages. The exact-build data review supports no required
off-device data collection/sharing in this mode; see docs/AD_FREE_DATA_REVIEW.md. The earlier +3 official-sample SDK probe passes UMP/ad load/show/
dismiss there. On 17 December the owner completed Remove Ads checkout on build 7
and the Mumbai verifier recorded an acknowledged grant. Continue with restore,
ad suppression, test-order revocation, on-device gameplay and the publisher’s
consent and interstitial checks. iOS still needs native validation, store setup
and Apple receipt verification; its scaffold retains com.mellowtock.pocketmayhem.
