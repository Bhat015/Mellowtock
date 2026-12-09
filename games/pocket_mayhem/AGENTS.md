# Pocket Mayhem working context

The user chose this concept and authorized design, implementation, testing and
eventual Android deployment, with iOS later. Work in deliverable milestones,
without arbitrary week-by-week scheduling. User wants good visuals/animations,
substantial content and restrained interstitial ads with one-time Remove Ads.
The Google Play developer account has been created; identity verification is
pending and phone verification is currently gated. The studio website at
https://mellowtock.web.app is live and verified. The AdMob account, Android app,
and interstitial unit have been created; payments remain incomplete, and
high-engagement settings and consent/privacy messaging are not yet confirmed.
On 2026-12-09 the user selected Mellowtock Games / mellowtock.com as the
publisher brand and domain to register, and confirmed individual residence in
India without a company. Purchase/connection of the selected custom domain is
not yet confirmed. Guide account setup first; user requested the next gameplay
milestone after setup. Do not treat the brand as a registered legal entity.
The game is now part of the Mellowtock monorepo at `games/pocket_mayhem/`.
The user authorized migration, README/media updates and pushing to GitHub while
they finish account setup; this repository work can proceed immediately.

Read README.md and docs/IMPLEMENTATION_STATUS.md first. Design intent lives in
docs/GAME_DESIGN.md and docs/CONTENT_PLAN.md. Future 144-level briefs are not
implemented levels: the actual first-playable registry has 24 validated boards.
Never claim the full campaign, duration, additional mechanisms or store payments
are finished without evidence. All modes must remain playable offline.

Core gameplay and UI have Android and web previews. Actual iOS testing, real
store-backed purchases, production signing, complete campaign content and physical
device profiling remain pending. Preserve existing level IDs/save compatibility.
Do not inflate content count with mirrored copies or unsolved random boards.

Use installed Flutter/Dart and project-local tools. Notify the user of substantial
downloads or resource use; do not change global SDK/JDK settings unnecessarily.
The machine's global Flutter JDK setting is incompatible with this Gradle version;
tools/build_android.sh runs Gradle with installed JDK17 without changing it.

Checks: flutter analyze; flutter test; python3 tools/test_release_config.py.
The native smoke runner only allows the dedicated PocketMayhem_API34 emulator.
tools/android_smoke.py --reset clears only that app's emulator test data.

The current physics kernel intentionally supports only a circle, segments,
springs and fan forces. Follow the architecture gate before adding articulated
or multi-body machinery. Keep visuals consistent with actual collision behavior.

Monetization is disabled by default. Test configuration uses official test IDs.
Owner-supplied Android AdMob IDs are recorded in `config/android.pending.json`
with both ad flags false. The permanent package, Remove Ads product, and real
purchase-verifier endpoint remain unconfirmed; the pending file must fail the
monetized-release checker. See `config/README.md` for readiness details. The
final-level ad-hook discrepancy is documented as a pending release fix in
`docs/MONETIZATION_AND_RELEASE.md`; recording IDs does not resolve it.
Never fake purchase success, trust a local entitlement flag, log receipt tokens,
or include private keys in Git. Production requires the documented verifier and
store configuration. The preview APK is development-signed and is not a Play
upload. User authorization for end-to-end work persists; request only information
actually needed to configure external accounts/services, not repeated permission
for already authorized development.
