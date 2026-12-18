# MellowtockGames monorepo — agent instructions

## Start here

Read [docs/PROJECT_HANDOFF.md](docs/PROJECT_HANDOFF.md) for the current state,
evidence, resource identities, code map and continuation paths. Read
[docs/DECISIONS.md](docs/DECISIONS.md) for durable scope choices. Then read the
nearest component instructions and README before editing:

- [Pocket Mayhem](games/pocket_mayhem/AGENTS.md)
- [Tidy Tuck](games/tidy_tuck/AGENTS.md)
- [Pondchime](games/pondchime/AGENTS.md)
- [Studio website](apps/website/AGENTS.md)
- [Purchase verification service](services/purchase_verifier/AGENTS.md)

Latest user instructions and evidence supersede old plans. Current implementation
and release records supersede original design proposals. Never equate a passing
test, implemented adapter, uploaded bundle or account verification with a public
release or completed store-purchase acceptance.

## Current direction

The ad-free **Pocket Mayhem 1.0.0 (5)** is public on the restored older Play account, package `com.mellowtock.games.pocketmayhem`. On 17 December the owner confirmed launch and the Play listing showed Install in India and the US. The existing +5 upload certificate is required for future bundles.

The next signed combined ads/Remove Ads candidate is **1.1.0 (7)**. See [games/pocket_mayhem/docs/NEXT_RELEASE.md](games/pocket_mayhem/docs/NEXT_RELEASE.md) for the exact internal-test and production checklist. The 6+ family audience, child/G ads for all choices, local neutral age choice, conservative interstitial limits and verified purchase ownership apply. Adult UMP messages follow the publisher's regional configuration. Checkout and server acknowledgement passed on 17 December. Continue with same-account restore, ad suppression, revocation of a confirmed test order, AdMob app readiness, consent and ad delivery. The owner confirmed seller verification on 18 December.

The exact publisher brand is **MellowtockGames**, without a space. The repository
and folder remain **Mellowtock**. It is an individual's publisher brand in India,
not a registered company. The canonical site is `https://mellowtock.web.app` and
the approved public support address is `ganeshbhat051@gmail.com`. Custom-domain
purchase/connection is unconfirmed.

Leave the owner's two older apps and newer-account draft unchanged. The owner
explicitly declined work on them. There is no automatic review-monitoring task.

**Tidy Tuck** (second game, added 10 December 2026) is a cosy packing puzzle
for **all ages, including children**. Package `com.mellowtock.games.tidytuck`,
its own upload key under `~/.mellowtock/signing/`. Source **1.0.1+2** contains the
completed [review fixes](games/tidy_tuck/docs/REVIEW_2026-12-11.md): **58 Flutter
tests, 18 Python checks and analyzer pass**. Signed +2 release checks, nine API 36 /
16 KiB native smoke checks and the +1→+2 progress/draft upgrade check passed;
see its [release record](games/tidy_tuck/docs/RELEASE_ACCEPTANCE.md). No physical-phone
test or Play upload was performed for this patch. The
signed/emulator-tested +1 is preserved in that game's `build/releases/ad-free-v1/`;
new +2 output goes to `build/releases/ad-free/`. The owner reports testing/review,
but its exact Play submission state and public availability remain unconfirmed.
Future advertising needs mixed-audience
age screening and child-directed treatment; the former no-age-screen plan is
superseded by the 11 December policy review. Its
monetisation plan is in `games/tidy_tuck/docs/MONETIZATION_PLAN.md`.

**Pondchime** is the third game, a single-player musical pond puzzle begun
18 December 2026. The playable 0.1.0+1 preview uses a separate Android
`.debug` identity. Keep the first public version ad-free. Follow the
[work log](games/pondchime/docs/STATUS.md) and [release plan](games/pondchime/docs/RELEASE.md).
Its proposed later ad limits apply only to this game.

## Repository and implementation rules

Keep one Git repository at this root. Games live in `games/<slug>/`, studio apps
in `apps/<slug>/`, services in `services/<slug>/`. Each owns its dependencies,
lockfiles, commands, tests and documentation. Do not create nested repositories,
submodules or speculative shared packages. Inspect `git status` and preserve
existing work before editing.

Pocket Mayhem uses Flutter widgets/custom painting and a bounded pure-Dart
one-biscuit physics kernel, not Flame/Forge2D. Preserve stable level IDs and save
migrations. Read its architecture before changing physics or adding mechanisms.
Android is the validated native target so far; an iOS scaffold is not iOS readiness.
Use the game helpers and local JDK 17 instead of changing global SDK/Java settings.

Run commands from the relevant component. Choose checks appropriate to the change
and follow the component's required validation. For documentation-only work,
check links, consistency and the diff; do not rerun expensive builds or capture
scripts without a reason. Historical test counts must be identified as historical.
CI configuration is in `.github/workflows/verify.yml`; inspect a run before
claiming it passed. CI does not sign, deploy or perform real-store acceptance.

Use only the documented dedicated AVDs for destructive native tests, and verify
both serial and AVD identity immediately before resets. Do not clear another app,
touch unrelated emulators or assume a previous device inventory is current.
Flag substantial downloads/resource use to the owner before starting them.

## Website and cloud boundaries

The website is live on Firebase Hosting project/site `mellowtock`. It uses built-in
Node modules and static templates, not a Flutter web deployment. Edit its `src/`
and `public/`, rebuild, check and inspect relevant browser behavior. Preserve the
Search Console tag, same-origin assets, font licenses, policies and public routes.

The owner authorized repository work, commits/push and deployment of the existing
studio website. Continue within the active task without repeating permission
requests. Website deployment is **Hosting only**; verify the public result. Do
not deploy because a task asks only for documentation or read-only review.

On 14 December the owner authorized payment deployment for the later Pocket Mayhem
update. Blaze is active and the Play product is configured. The dated
[payment deployment record](services/purchase_verifier/DEPLOYMENT.md) gives the
actual cloud state, remaining owner actions and test evidence. Use this record
before deploying or selecting a billing AAB.

## Documentation, data and publication

Keep the root catalog, handoff, component READMEs and release records consistent
when behavior/status changes. Use repository-relative links. Keep exact candidate
hashes and test evidence in `games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md`.
Preserve historical records with dates; do not leave obsolete pending steps as
current instructions after evidence establishes completion.

Use actual gameplay captures for game screenshots/clips and label generated key
art separately. Browser and Android captures retain their own provenance. Do not
present ignored local APKs/build directories as hosted GitHub downloads or add a
Play download button before the real public listing is checked.

The build-5 ad-free data review is specific to its inactive SDK paths. It is not
a certification, packet trace or proof about a later monetized build. Website
Hosting and support email process information separately. Update policy/store
answers when SDK behavior changes; never invent completed compliance or consent.

Never commit signing keys, passwords, tokens, purchase receipts, service-account
credentials, private identity documents or account screenshots. Do not print
credential contents. Restore existing signing configuration securely on a fresh
checkout; do not regenerate the published app's key. Public package/AdMob/project
identifiers are not credentials. Preserve third-party licenses; a public repo
does not authorize selecting a repository-wide open-source license for the owner.

GitHub destination: `https://github.com/Bhat015/Mellowtock`, branch `main`.
Commit/push authorization persists, but inspect staged files and report what was
actually verified. Do not alter unrelated apps or publish a store release merely
because a documentation task mentions the release workflow.
