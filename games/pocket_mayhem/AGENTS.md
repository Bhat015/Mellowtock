# Pocket Mayhem working context

The owner chose Pocket Mayhem under Mellowtock Games and authorized end-to-end
implementation, design, tests, commits/push and Firebase website deployment.
The latest instruction is gameplay QA, family ads/consent, purchase integration
and release preparation while the older publisher account is being restored. Do not stop coding because
an external store task is pending. iOS is a later native-release step.

Read README.md and docs/IMPLEMENTATION_STATUS.md first. Actual content is in
lib/game/levels.dart and generated_content.dart, with authoring sources and the
per-board QUALITY_LEDGER.md under tools/content/. The original design briefs are
historical intent; they are not a second runtime registry.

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
current suite has 1,364 passing Flutter tests and 15 Python configuration tests.
Backend tests have 26 unit/adapter/probe cases plus 4 Firestore emulator cases. These
counts are a baseline; update them when meaningful coverage changes.

Use installed tools. Notify the owner of substantial downloads/resource use.
Do not change global Flutter/JDK settings. tools/build_android.sh and
build_release.sh use local JDK 17; release packaging uses the private upload key.
Signing material is under ~/.mellowtock/signing and ignored android/key.properties;
never commit it or print passwords. The current package remains
com.mellowtock.pocketmayhem, version 1.0.0+3. A future fresh-package build on the
restored old account is proposed; consult docs/RELEASE_ACCEPTANCE.md before changing it. The old unpublished prototype package
has its own Android sandbox; it cannot automatically share data with the new one.

The native smoke tool may clear data only on the dedicated PocketMayhem_API34
or PocketMayhem_API36_16K emulator. Do not reset other emulators, devices or user apps. Signed output lives
under ignored build/app/outputs; local artifacts are not GitHub downloads.

## Account and release state

The newer Play account is verified and holds the current app draft. The owner’s
2020/2021 account is restricted for identity verification; uploaded replacement
documents are being reviewed. After restoration the chosen route is a fresh app
with a new package, not transfer. Leave current source identity intact for now.
AdMob payments are complete, high-engagement ads are off and the consent message
is a draft. Product activation, final publisher configuration and real store
testing remain external tasks.

Audience includes children and families. Every selected age band receives child
ad treatment, G content and UMP under-age treatment. Unknown age suppresses ads;
no birthdays or age bands go to servers. Preserve Android AD_ID/AdServices
permission removal, grown-up action checks, freely accessible privacy notice and
no persistent banner. These controls are not a claim of legal certification.
The publisher is an individual in India using Mellowtock Games as a brand, not
an incorporated company. Support email: ganeshbhat051@gmail.com.
The verified website is https://mellowtock.web.app. Custom-domain purchase is
unconfirmed. The public app-ads.txt is already hosted at that origin.

AdMob's real public IDs and package/product choices are in
config/android.pending.json, with both ad flags false and no verifier endpoint.
The signed preview helper loads this file explicitly; sales/ads remain disabled.
Remove Ads product pocket_mayhem_remove_ads must be created in Play. The backend
at ../../services/purchase_verifier is implemented and tested locally, not deployed
or authorized in Play. Follow its runbook and docs/PLAY_CONSOLE_HANDOFF.md before
enabling commerce. Never fake purchase success, trust local entitlement flags,
log purchase tokens or add private credentials to the client/repository.

Daily/final-campaign exits and replay completions cannot create ad opportunities.
Preserve the first 10-completion / 10-active-minute protection, 4-new-win/5-active-minute
spacing, 2/session and 4 per rolling 24 hours limits, consent/foreground/readiness gates and
suppression while ownership is unresolved. Retries remain immediate and free.

The signed +3 preview passes gameplay/persistence on API 36 with 16 KiB pages;
a separate official-sample SDK probe passes UMP, ad load/show/dismiss there.
Complete physical-device, live billing/refunds/consent/ad and store review checks
before calling the commercial release ready. iOS still needs
its native validation, store setup and Apple receipt verification.
