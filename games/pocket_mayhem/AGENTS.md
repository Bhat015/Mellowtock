# Pocket Mayhem working context

The owner chose Pocket Mayhem under MellowtockGames and authorized end-to-end
implementation, design, tests, commits/push and Firebase website deployment.
The first public release remains ad-free on the restored older publisher account.
On 11 December the owner authorized preparing the next ads/Remove Ads update
while +5 is reviewed. Read docs/NEXT_RELEASE.md; cloud configuration and real
store acceptance remain pending, not presumed complete. Do not stop coding because
an external store task is pending. iOS is a later native-release step.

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

Run flutter analyze, flutter test and python3 tools/test_release_config.py. The
11 December suite has 1,373 passing Flutter tests and 19 Python configuration tests.
Backend tests have 31 unit/adapter/probe/configuration cases plus 4 Firestore emulator cases. These
counts are a baseline; update them when meaningful coverage changes.

Use installed tools. Notify the owner of substantial downloads/resource use.
Do not change global Flutter/JDK settings. tools/build_android.sh and
build_release.sh use local JDK 17; release packaging uses the private upload key.
Signing material is under ~/.mellowtock/signing and ignored android/key.properties;
never commit it or print passwords. The current package remains
com.mellowtock.games.pocketmayhem. Source for the next local candidate is
1.1.0+6; the submitted ad-free version is 1.0.0+5 on the restored account. Play accepted this package and Production release 5
(1.0.0) is In review in the owner's 10 December 2026 screenshot, supplied after
commit 3065c6e. Do not rebuild or re-upload version code 5 without a concrete
need; any changed upload must use code 6 or higher. Preserve the submitted
artifacts and hashes in docs/RELEASE_ACCEPTANCE.md. The old unpublished prototype package
has its own Android sandbox; it cannot automatically share data with the new one.

The native smoke tool may clear data only on the dedicated PocketMayhem_API34
or PocketMayhem_API36_16K emulator. Do not reset other emulators, devices or user apps. Signed output lives
under ignored build/app/outputs; local artifacts are not GitHub downloads.

## Account and release state

The owner's 2020/2021 Play account is restored and account Policy status is clear.
The chosen route is a fresh app/package there, not a transfer. The newer account's
com.mellowtock.pocketmayhem draft remains untouched. Do not repair, delete or
unpublish the two older apps: the owner declined that work.
The same user-supplied screenshot shows 178 countries/regions, 0 installs and
a temporary package-based unreviewed app name. It establishes accepted upload
and production review, not public approval, an internal-track run, physical-phone
testing, the exact country list or the submitted declaration answers. Record new
Console evidence before changing that status; do not claim the game is live yet.
AdMob payments are complete, high-engagement ads are off and the consent message
is a draft. Product activation, commercial publisher configuration and real
purchase/ad testing remain deferred external tasks, not first-release blockers.

The owner confirmed ages 6 and up as the intended audience, including children
and families. Future advertising builds give every selected age band child
ad treatment, G content and UMP under-age treatment. Unknown age suppresses ads;
no birthdays or age bands go to servers. Preserve Android AD_ID/AdServices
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
Remove Ads product pocket_mayhem_remove_ads must be created in Play. The backend
at ../../services/purchase_verifier is implemented and tested locally, not deployed
or authorized in Play. Follow its runbook and docs/PLAY_CONSOLE_HANDOFF.md before
enabling commerce. Never fake purchase success, trust local entitlement flags,
log purchase tokens or add private credentials to the client/repository.

Daily/final-campaign exits and replay completions cannot create ad opportunities.
Preserve the first 10-completion / 10-active-minute protection, 4-new-win/5-active-minute
spacing, 2/session and 4 per rolling 24 hours limits, consent/foreground/readiness gates and
suppression while ownership is unresolved. Retries remain immediate and free.

The signed +5 ad-free release submitted for review passes gameplay/persistence and launch UI checks
on API 36 with 16 KiB pages. The exact-build data review supports no required
off-device data collection/sharing in this mode; see docs/AD_FREE_DATA_REVIEW.md. The earlier +3 official-sample SDK probe passes UMP/ad load/show/
dismiss there; production and current-package real billing still need acceptance.
Physical-device and Play-installed gameplay acceptance are not yet evidenced;
Google's production review is in progress. Live billing/refunds/consent/ad checks
belong to a later monetized update. iOS still needs native validation, store setup
and Apple receipt verification; its scaffold retains com.mellowtock.pocketmayhem.
