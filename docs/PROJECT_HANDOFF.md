# MellowtockGames — project and agent handoff

Last reconciled **18 December 2026 (Asia/Kolkata)**.

**Pondchime**, the third game, is a playable ad-free **0.1.0+1 preview**.
See its [README](../games/pondchime/README.md), [dated evidence](../games/pondchime/docs/STATUS.md)
and [implementation plan](../games/pondchime/docs/PLAN.md). The preview
uses `com.mellowtock.games.pondchime.debug`. No production upload identity,
Play registration, release signing or website publication has been completed
for this game. Continue with phone and player tests before content lock.

The owner confirmed the ad-free **Pocket Mayhem 1.0.0 (5)** launch. The [public Play listing](https://play.google.com/store/apps/details?id=com.mellowtock.games.pocketmayhem) showed Install in India and the US and links to the correct developer website and privacy page. **1.1.0 (7)** is the signed combined ads/Remove Ads candidate for internal testing. Start with the [release checklist](../games/pocket_mayhem/docs/NEXT_RELEASE.md) and [artifact record](../games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md).

The Mumbai verifier recorded a valid, acknowledged Remove Ads purchase after the owner completed checkout on build 7 on 17 December. Continue with same-account restore, ad suppression and refund/revocation of a confirmed license-test order. On 18 December the owner confirmed AdMob seller verification. Check the separate app readiness status and consent message publication in AdMob. [Payment deployment](../services/purchase_verifier/DEPLOYMENT.md)

Tidy Tuck's source review fixes are complete in **1.0.1+2**, with **58 Flutter
tests, 18 Python checks and analyzer passing**. Signed ad-free release checks,
nine API 36 / 16 KiB native checks and a +1→+2 save-upgrade check passed. No
physical-phone test or Play upload was performed for this patch. The owner
reports testing/review, but its exact Play
submission state and public availability are not confirmed by Console evidence.
See [the dated Tidy review](../games/tidy_tuck/docs/REVIEW_2026-12-11.md).

## Read first

1. Read the root [AGENTS.md](../AGENTS.md) and this handoff.
2. Read the nearest component instructions and README before editing:
   [game](../games/pocket_mayhem/AGENTS.md),
   [Tidy Tuck](../games/tidy_tuck/AGENTS.md),
   [Pondchime](../games/pondchime/AGENTS.md),
   [website](../apps/website/AGENTS.md),
   [purchase service](../services/purchase_verifier/AGENTS.md).
3. Use the [decision record](DECISIONS.md) for scope choices and their reasons.
   For exact release-candidate evidence, read the
   [release record](../games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md) and
   [ad-free data audit](../games/pocket_mayhem/docs/AD_FREE_DATA_REVIEW.md).

The latest owner instruction and evidence take precedence over older proposals.
Current implementation/release records take precedence over the original game
design and signup instructions. An implemented feature, passing local test,
uploaded bundle, approved release and public installation are different states;
record which one was actually observed.

Store policies, console navigation and SDK requirements can change. The existing
runbooks retain their dated official references; recheck those sources for a
future submission or monetization change instead of treating this snapshot as
an evergreen policy guarantee.

## What has been completed

| Area | Completed work | Remaining or intentionally deferred |
| --- | --- | --- |
| Studio and repository | Selected publisher identity; organized one Git monorepo; committed game/website media and development guides; pushed to GitHub. | No repository-wide open-source license selected. |
| Tidy Tuck (second game) | Complete game and signed ad-free 1.0.1+2 review patch: 58 Flutter/18 Python checks, analyzer, release checks, nine API 36 / 16 KiB smoke checks and +1→+2 progress/draft upgrade passed. Earlier +1 preserved; store assets and live website page prepared. See [review](../games/tidy_tuck/docs/REVIEW_2026-12-11.md) and [status](../games/tidy_tuck/docs/IMPLEMENTATION_STATUS.md). | Confirm actual Play status and upload the intended patch only after inspecting it; physical-phone test; future mixed-audience ad flow, AdMob app, product and separate verifier. |
| Pocket Mayhem | Authored campaign, rotating daily catalog, optional mastery, cosmetics, local saves, audio, accessibility controls, Android build tools and tests. | Physical-phone acceptance, player feedback and measured long-session performance are not established by automated tests. |
| Website | Live Firebase Hosting studio/game/support/privacy/terms pages, actual gameplay media, Search Console tag and app-ads.txt. | Public Android listing verified. Custom domain purchase/connection unconfirmed. |
| Accounts | New personal Play account created earlier; older account subsequently recovered and verified. Owner reported AdMob payment setup complete. | Older apps and newer-account draft deliberately untouched. Do not infer all account fields from release submission. |
| First release | Fresh package accepted; signed ad-free AAB/APK checked; native emulator acceptance recorded; production release 5 submitted for 178 countries/regions. | Public Install listing checked in India and US on 17 December. Physical-phone upgrade and monetization acceptance are next. |
| Future commerce | Conservative interstitial policy, consent/age handling, purchase client and Android verification service implemented and locally tested. | The [deployment record](../services/purchase_verifier/DEPLOYMENT.md) tracks the active Play product, cloud resources and remaining Play purchase/refund/restore checks. Live AdMob readiness and consent are separate. |
| iOS | Flutter/iOS scaffold retained for later expansion. | Native build, device validation, Apple account/store work and iOS purchase verification. |

## Tidy Tuck at a glance

| Item | Value |
| --- | --- |
| Folder | [games/tidy_tuck](../games/tidy_tuck/README.md) |
| Package | `com.mellowtock.games.tidytuck` |
| Patch candidate | `1.0.1+2`, signed ad-free; release checks, nine API 36 / 16 KiB native checks and +1→+2 save-upgrade check passed. Exact evidence is in [RELEASE_ACCEPTANCE.md](../games/tidy_tuck/docs/RELEASE_ACCEPTANCE.md). |
| Preserved candidate | Signed/emulator-tested `1.0.0+1` under the game's `build/releases/ad-free-v1/`; new +2 output uses `build/releases/ad-free/`. |
| Source verification | 58 Flutter tests, 18 Python checks, analyzer clean; [dated review and limitations](../games/tidy_tuck/docs/REVIEW_2026-12-11.md). |
| Upload key | `~/.mellowtock/signing/tidy-tuck-upload.jks` (private, back it up) |
| Audience | All ages including children (Families program) |
| Console reference (confirm current state first) | [PLAY_CONSOLE_HANDOFF.md](../games/tidy_tuck/docs/PLAY_CONSOLE_HANDOFF.md) |
| Monetisation | [MONETIZATION_PLAN.md](../games/tidy_tuck/docs/MONETIZATION_PLAN.md): ad-free 1.0, interstitials + Remove Ads in 1.1 |
| Website | <https://mellowtock.web.app/games/tidy-tuck>, home card and policy updates deployed to Firebase Hosting on 10 December 2026 (owner-approved) and checked over HTTPS |

## 11 December next-update work

- Pocket Mayhem: bounded store connection/product queries; retry after transient
  unavailability; suppress ads immediately during reconnect and purchase receipt.
  Regression tests cover late responses, cached ads and restored ownership.
- Added `monetization-test`: official Google test ads plus a real verifier/Play
  purchase path, separate from ads-only and billing-only tests. Product/endpoint
  placeholders fail validation. Test ads do not make store purchases free.
- Source checks: clean analyzer, **1,373 Flutter tests**, **19 Python config
  tests**. Backend: **31 unit/config tests + 4 Firestore emulator tests**, audit 0.
  Fresh native candidate evidence belongs in the game release record, not the
  historical build-5 table below.
- Read-only Firebase discovery found billing disabled; required purchase APIs
  disabled; intended runtime service account/topic absent. No cloud resources,
  APIs or IAM grants were changed. The service now has a tested local deployment
  preflight requiring an explicit disabled/test/production choice.
- Tidy Tuck's save failure, stale hint, hint-history, draft-rotation, privacy
  access, reduced-motion and small-screen fixes are complete in source 1.0.1+2.
  The [review](../games/tidy_tuck/docs/REVIEW_2026-12-11.md) records 58 Flutter /
  18 Python checks, the independent layout recheck and bounded content audit.
  Shipped board IDs remain stable. Signed +2 release checks and nine native smoke
  checks passed; installing over +1 retained completed box 1 and a partial box 2
  legacy draft. Reports are in that game's local `artifacts/native-qa/ad-free-1.0.1+2/`
  and `artifacts/native-qa/v2-upgrade/`. Physical-phone testing and Play upload were
  not performed for this patch.
- Corrected the website's future Tidy advertising promise: mixed-audience age
  screening must be addressed before enabling ads. Hosting-only correction
  deployed 11 December and all six public routes plus app-ads.txt matched the
  built files over HTTPS. Current app policy scope remains the ad-free releases.

## Identity and resources

| Item | Value / source of truth |
| --- | --- |
| Exact publisher display name | **MellowtockGames** — no space; the earlier spaced name was unavailable. |
| Repository and local folder | [Bhat015/Mellowtock](https://github.com/Bhat015/Mellowtock), folder `Mellowtock`, branch `main`. Do not rename the repo to match the display-name spelling. |
| Owner context | Individual resident in India; the brand is not an incorporated company. |
| Approved public support | `ganeshbhat051@gmail.com` |
| Canonical public site | <https://mellowtock.web.app/> |
| Firebase project / Hosting site | `mellowtock` / `mellowtock` |
| Game / permanent Android package | Pocket Mayhem / `com.mellowtock.games.pocketmayhem` |
| Submitted release | `1.0.0+5`, ad-free, no in-app purchases; intended audience ages 6 and up, including children and families. |
| Website identity and verification | [site.mjs](../apps/website/src/site.mjs); preserve its exact Search Console verification tag. |
| Future public Android monetization configuration | [android.pending.json](../games/pocket_mayhem/config/android.pending.json); ads and purchases disabled, no verifier endpoint. |

The selected `mellowtock.com` domain is not confirmed purchased or connected.
Search Console and website verification were completed for the earlier account
setup. Association specifically with the restored older Play account is not
separately evidenced. Do not demand re-verification unless Console requests it.

Account numbers, private identity screenshots, residential details, banking
information and credential contents do not belong in this public handoff. The
owner's authenticated Console is the authority for those details. Public package,
AdMob and Firebase project identifiers are configuration identifiers, not secrets.

## What Pocket Mayhem actually does

The player arranges a small contraption to deliver one biscuit into a bowl.
Play is a short, repeatable puzzle session with free retries and hints, not a
timed energy system. The implemented catalog contains:

- **144 campaign boards across six worlds**, 24 boards each, stable IDs 1–144.
- **30 authored daily boards**, IDs 1001–1030, rotating by UTC date with a
  seven-day archive. This is a repeating catalog, not unlimited generated content.
- **111 optional mastery goals**: 60 Craft and 51 Remix goals across 81 boards.
- Nine earned cosmetic biscuit/trail styles; world progression uses ordinary
  deliveries, with the next world opening after 18 wins in the preceding world.
- Local progress/drafts, undo/retry/hints, music/effects/haptics controls, reduced
  motion and tap alternatives to dragging.

Flutter widgets and a custom painter sit above a small pure-Dart simulation:
one moving biscuit, static segments, bounded forces and explicit contact circuits,
stepped at 120 Hz. Ramps, springs, fans, bounce pads, conveyor belts, switches,
shutters and linked fans are implemented. Flame and Forge2D are **not installed**.
The original many-body/lever/domino ideas were replaced by this bounded scope.
Do not add decorative motion and describe it as physically simulated machinery.

The bowl requires a valid descending entry through its open top. The painter
does not grant wins. Changes to solver constants, geometry or goals must revalidate
canonical and optional routes. Preserve shipped level IDs, `progress.v2` and its
v1 migration; existing saves are a compatibility contract. The known Workshop
level 16 helper-removal exception is documented in the content records and does
not justify silently replacing a shipped board.

The core game is offline and has no login, cloud saves, chat, leaderboard,
analytics or push notifications. Passing puzzle solutions does not prove human
difficulty, enjoyment or a specific number of hours of entertainment.

## Current release and evidence boundaries

The 10 December screenshot recorded the original submission. Public availability was confirmed on 17 December. The submission showed the following.

- Production **release 5 (1.0.0), In review** for
  `com.mellowtock.games.pocketmayhem`.
- **178 countries/regions** configured and **0 installs** at that moment.
- A temporary package-based unreviewed app name. This is not evidence that the
  final store title must be renamed in source.

This supersedes earlier statements that package availability or the first upload
was pending. It does not prove public availability, physical-device testing,
internal test completion, each selected country, or every form answer. A combined
track label mentioning desktop or XR is not proof those platforms were tested.

The release source milestone is commit **`3065c6e`**. The current signed files are
local ignored artifacts under `games/pocket_mayhem/build/releases/ad-free/`:

- `pocket-mayhem-ad-free.aab` — Play upload artifact.
- `pocket-mayhem-ad-free.apk` — native acceptance/install artifact.
- `manifest.json` — exact version, configuration digest, sizes and hashes.

Use the [release record](../games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md) for the
authoritative recorded hashes. The screenshot confirms package/version, not the
uploaded bytes' digest. A rebuild need not produce identical bytes. Keep the
accepted candidate and record; do not rebuild or re-upload version code 5 merely
because another agent starts work. A necessary subsequent upload needs **version
code 6 or higher**, the same package and the established signing route.

Recorded checks from the release work, **not rerun by this documentation task**:

| Evidence | Recorded result / limitation |
| --- | --- |
| Flutter source and behavior | Clean analyzer; 1,367 Flutter tests passed. |
| Android configuration | 17 Python configuration tests passed. |
| Signed artifacts | Signature, merged manifest, ZIP alignment and 16 KiB alignment of 12 native 64-bit libraries checked; target API 36, minimum API 24. |
| Exact ad-free APK | Dedicated API 36 / 16 KiB-page emulator acceptance: launch, background/resume, real win, next puzzle, wrong-layout failure, retry and retained progress after restart; empty crash buffer. |
| Store media | Fresh unedited 1080 × 1920 Android home/puzzle/delivery screenshots for build 5; older browser/gameplay media retains its own provenance. |
| Purchase backend | 26 unit/adapter/probe tests plus 4 Firestore emulator tests passed locally; no live merchant acceptance implied. |
| Data review | Source, configuration, merged native manifest and native initialization inspection support the ad-free data declaration. This was not a reliable runtime packet capture or independent certification. |

Historical v3/v4 preview and sample-ad evidence remains dated in the game docs.
It is not evidence that publisher ads or billing work in build 5. Physical-phone
acceptance and production installation remain separate from emulator tests.

## First-release data and deferred monetization

The owner explicitly chose **ad-free first release**, then advertising later.
Build 5 hides age-for-ads, advertising, purchase and restore controls. It retains
ordinary privacy/terms/support access. SDK libraries are packaged but their
advertising, consent, billing and verifier paths are inactive. Bundled media and
local saves remain on the device. See the exact scope and limits of the
[ad-free data review](../games/pocket_mayhem/docs/AD_FREE_DATA_REVIEW.md).

Do not confuse that app audit with the website: Firebase Hosting handles request
information such as IP addresses, and voluntary support emails contain the
sender's information. Future monetization requires a new audit, policy and store
declarations; do not reuse build 5's no-collection/no-sharing answers unchanged.

The later-update implementation has no banner ads. Interstitials are eligible
only at an explicit Next boundary after a new campaign completion: initial
protection of ten distinct wins and ten active minutes, then at least four new
wins and five active minutes between ads, at most two per session and four in a
rolling day. Failure, retry, replay and daily play do not trigger forced ads.
Do not relax these limits as a routine configuration change.

Advertising builds include a local neutral age choice; unknown age suppresses
ads. All implemented age bands use child-directed/G-rated requests, with the
separate UMP flag for under-18 choices only. Adults can receive regional messages. The grown-up entry check is not identity verification
or a claim of legally verified parental consent. Audience handling must remain
consistent with the confirmed ages 6+ family audience.

The active nonconsumable is `pocket_mayhem_remove_ads` with the backward-compatible
Buy option `buy` in 174 countries and regions. Its displayed US product age
rating is 13+ where applicable. On 14 December Play returned configured prices
of ₹150 in India and US$1.59 in the US. The app reads its local price from Play.
Ownership requires server verification of a Play purchase.

Owner-reported AdMob setup: Android app/interstitial created, payment setup fixed,
high-engagement ads off, consent message saved **as a draft**. Public IDs and the
seller line are recorded in the component docs/configuration. Store linkage,
app-ads.txt verification, readiness approval and actual published consent behavior
remain unconfirmed. Keep the existing AdMob record; changing Play accounts did
not by itself require another advertising account.

The owner confirmed Blaze and authorized payment deployment. The [14 December
payment handoff](../services/purchase_verifier/DEPLOYMENT.md) records the real
resources, release artifact, independently checked behavior and remaining steps.
Only adult license testers should exercise the internal billing candidate.

## Where to work

| Need | Entry point |
| --- | --- |
| Game behavior, UI, local saves, limitations | [Game README](../games/pocket_mayhem/README.md), [implementation status](../games/pocket_mayhem/docs/IMPLEMENTATION_STATUS.md), [architecture](../games/pocket_mayhem/docs/ARCHITECTURE.md). |
| Puzzle/physics/content authoring | `games/pocket_mayhem/lib/game/`, [content tool instructions](../games/pocket_mayhem/tools/content/README.md), [quality ledger](../games/pocket_mayhem/tools/content/QUALITY_LEDGER.md). |
| Game controls and rendering | `games/pocket_mayhem/lib/ui/`; read the actual-font, gesture and framing regressions before changing layouts. |
| Save and device services | `games/pocket_mayhem/lib/services/`; `game_store.dart` and `game_progress.dart` own migration, persistence and recovery. |
| Ads/consent/purchases | `games/pocket_mayhem/lib/services/monetization/`, [monetization runbook](../games/pocket_mayhem/docs/MONETIZATION_AND_RELEASE.md). |
| Play review, submission or a later update | [Console handoff](../games/pocket_mayhem/docs/PLAY_CONSOLE_HANDOFF.md), [release evidence](../games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md), [store assets/copy](../games/pocket_mayhem/docs/store/README.md). |
| Studio copy, policies, download link or Hosting | [Website README](../apps/website/README.md); edit `src/` and `public/`, not generated `dist/`. |
| Real Android purchase verification | [Service README](../services/purchase_verifier/README.md); `src/core.mjs`, `google-play.mjs`, `firestore-store.mjs`, `index.mjs`. |
| Historical design and visual provenance | [Decision record](DECISIONS.md), [game design](../games/pocket_mayhem/docs/GAME_DESIGN.md), [art direction](../games/pocket_mayhem/docs/ART_DIRECTION.md), [capture provenance](../games/pocket_mayhem/docs/media/PROVENANCE.md). |

## Development and validation

Start with `git status --short` and preserve existing work. Components own their
dependencies and lockfiles; there is no root npm application. The current game
toolchain is Flutter **3.41.4**, Dart **3.11.1** and Android JDK **17**. The website
needs Node 20+ and no npm packages; the service targets Node 22.

For game changes, from `games/pocket_mayhem`:

```sh
flutter pub get
flutter analyze
flutter test
python3 tools/test_release_config.py
# Optional local browser preview:
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765
```

Android helpers are `bash tools/build_android.sh` for debug and
`bash tools/build_release.sh ad-free` for a deliberately needed signed ad-free
candidate. **Do not use mode `production` for the ad-free launch**: that mode is
the future monetized configuration. Preview, ad-free, ad-test, billing-test, monetization-test and
production outputs are isolated under their own `build/releases/<mode>/` folders.
Read the game instructions before building; a build overwrites that mode's local
artifact paths. The helper selects JDK 17 without changing global Flutter/Java
configuration. `POCKET_MAYHEM_JAVA_HOME` can supply its location.

### Recover Android upload signing

Each game has an existing upload identity. On 14 December both private keys on the
development Mac signed a fresh temporary test file and matched the public
certificates in their preserved signed AABs.
The release check validates the AAB and APK signers. Pocket Mayhem's checker
also rejected a valid Tidy Tuck bundle. These are upload certificates. In Play
Console use **App integrity → App signing → Upload key certificate** for comparison.

| Game | Private file under `~/.mellowtock/signing/` | Upload certificate SHA-256 |
| --- | --- | --- |
| Pocket Mayhem | `pocket-mayhem-upload.jks` | `C2:4F:61:20:6B:FA:7B:D6:22:94:BD:F0:E2:CD:74:18:D8:21:91:8A:9A:55:C3:97:98:87:8E:6A:EF:B7:9E:F2` |
| Tidy Tuck | `tidy-tuck-upload.jks` | `F5:92:38:20:C8:E5:D6:B7:CC:60:B1:A9:B6:A5:77:7B:FD:6D:B6:EC:45:D7:89:2C:6D:A3:C6:1E:A0:64:9E:AB` |

The matching `.password` files are in that private directory. Each game's ignored
`android/key.properties` contains signing credentials and the local keystore path.
Restore the keystores and credentials from an owner-controlled encrypted backup
on a replacement Mac, adjust the private paths, and run the release checker.
Public Git history contains the build tools and public fingerprints. An independent
off-device recovery copy has not been verified. The owner should keep one and
check that it can restore both established identities.

For website implementation changes, from `apps/website`:

```sh
npm run build
npm run check
npm run preview
```

Inspect the browser result and follow the website README for visual captures.
`npm run deploy` builds/checks and deploys **Hosting only** to `mellowtock` when
website publication is in scope. It does not deploy the purchase service. Verify
public routes after deployment. Do not deploy merely to update handoff markdown.

For backend changes, follow its README for Node checks and Firestore emulator
tests. Do not substitute the real project for its `demo-purchase-verifier` test
project. Use the [deployment record](../services/purchase_verifier/DEPLOYMENT.md) for
the existing resources and app-specific permissions.

The [GitHub Actions workflow](../.github/workflows/verify.yml) is configured for
pushes to `main` and pull requests. It runs game analysis/tests/config checks/web
build, website build/check and service syntax/unit checks. It does **not** sign
Android artifacts, run native or Firestore-emulator acceptance, verify purchases,
deploy Firebase or publish to Play. Inspect a run before calling CI green.

Use only the dedicated `PocketMayhem_API34` or `PocketMayhem_API36_16K` AVDs for
destructive game smoke tests. Recheck actual serial and AVD name before data
clears/install/reset commands; prior device inventories are not current facts.
Do not touch unrelated running emulators, apps or user data. Report substantial
SDK/browser downloads or resource demands before starting them.

## Next steps by situation

| Situation | Continue with |
| --- | --- |
| First public release | Install the public ad-free build from Play to exercise the upgrade path. Use the 1.1.0 (7) internal candidate and steps linked above. |
| Review requests a correction | Record Google's exact issue and affected artifact. Determine whether it needs a Console/copy fix or code change. If rebuilding, use code 6+, retain the package/signing/save compatibility, and update exact release evidence. |
| Gameplay bug or feedback | Reproduce with puzzle ID, steps, device/build and expected/observed result. Add meaningful regression coverage, fix, run affected checks, and preserve the submitted candidate separately. |
| Monetized update requested | Resume at restore, ad suppression and test-order revocation on build 7. Check AdMob app readiness, consent and a level-complete test ad. Update the Play declarations and listing for the ad-supported build. |
| Pondchime | Test first-loop clarity, real sound latency and voluntary replay. Follow the [planned release gates](../games/pondchime/docs/RELEASE.md). |
| Another game is requested | Create `games/<slug>/` with its own instructions, dependencies, assets and release identity. Add it to the root catalog and studio site when appropriate. Keep product and ad identifiers separate. |
| iOS requested | Treat it as its own native/store validation project. Existing Flutter source does not establish iOS readiness or cross-store ownership transfer. |

The older two apps and the newer account's Pocket Mayhem draft are outside current
work. Keep them unchanged unless the owner gives a new instruction. If a future
account-level notice appears, report it with evidence instead of assuming an old
per-app warning blocks this release.

## Keeping this handoff useful

When state changes, update this dated snapshot and the relevant detailed record,
then align root/game/website README claims. Keep exact hashes in the release
record, implementation detail in component docs and durable rationale in
[DECISIONS.md](DECISIONS.md). Record test commands, results and build scope without
presenting old checks as newly run. Retain historical evidence with clear dates.
Commit and push authorized work; never include keys, tokens, receipts or private
Console screenshots. Public source does not grant permission to invent a license.
