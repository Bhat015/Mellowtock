# MellowtockGames monorepo

This repository contains independent games and studio applications published
under MellowtockGames.
Each game lives at `games/<game_slug>/` with its own dependencies, build tools,
tests, README and detailed instructions. Keep one Git repository at this root;
do not create nested repositories or submodules for games or studio apps.
Studio applications live at `apps/<app_slug>/`.

## Current game

Read `games/pocket_mayhem/AGENTS.md`, its README and implementation status before
changing Pocket Mayhem. It has 144 campaign puzzles across six worlds, 30 separate
daily puzzles, and 111 optional mastery goals. Never equate local implementation
with real-store acceptance or public release.

Run game commands from that game's directory:

```sh
cd games/pocket_mayhem
flutter pub get
flutter analyze
flutter test
python3 tools/test_release_config.py
```

Pocket Mayhem targets Android first, with iOS validation still pending. Use its
JDK 17 Android helper on the current development Mac instead of changing global
SDK configuration. Keep per-game lockfiles. Introduce shared packages only when
there is an actual shared implementation, not speculative abstractions.

## Documentation and publication

Keep the root game catalog and each game's README consistent. Use repository-
relative links, committed media under each game's `docs/media/`, and actual
gameplay captures for screenshots or clips. Label generated key art separately.
Do not link ignored local APKs/build directories as if GitHub hosts them.

The public GitHub destination is `https://github.com/Bhat015/Mellowtock`.
The user explicitly authorized the monorepo migration, README/media updates,
commits and push, and building and deploying the studio website to the existing
Firebase Hosting project/site `mellowtock`. Account setup does not block these
authorized repository and website tasks.

On 10 December 2026 the owner's 2020/2021 personal Play account was restored.
The identity email confirms verification and account Policy status reports no
issues. Publish a fresh app there using com.mellowtock.games.pocketmayhem; first
Play upload confirms package availability. The newer account's existing draft
remains untouched. The owner explicitly declined work on the two older apps.
The user authorized gameplay, ads/consent, purchase and release-preparation work
while waiting. Store publication is not complete.

The owner chose an ad-free first public release, with ads and Remove Ads deferred
to a later update. No purchase backend, merchant setup or AdMob approval blocks
this initial release. The confirmed target audience is ages 6 and up, including
children and families. All ad age bands in future advertising builds receive
child-directed/G-rated treatment, UMP has its separate under-age flag, and a
neutral age-band choice stays on the device. Unknown age disables ad requests.
Preserve the no-banner decision and conservative interstitial limits. Website ownership verification in Search Console and Play Console is
complete. AdMob's Android Pocket Mayhem app and interstitial were created on
9 December 2026; the owner supplied their public IDs and seller declaration.
AdMob payment setup is complete and high-engagement ads are off. The consent
message is saved as a draft, not published. App-ads.txt verification and app
readiness approval remain pending. Purchase/connection of the selected `mellowtock.com`
domain remains unconfirmed. Treat MellowtockGames as the selected publisher brand of an
individual in India, not as a registered legal company. Preserve licensing for
bundled third-party assets; publishing source does not authorize choosing an
open-source license on the owner's behalf.

## Studio website

Read `apps/website/README.md` before changing the site. It uses Node.js 20 or
newer, built-in Node modules and no npm dependencies. Run its commands from
`apps/website`; edit `src/` and `public/`, then regenerate `dist/`. Do not edit
generated pages as the source of truth.

The canonical origin is `https://mellowtock.web.app`. Public routes are `/`,
`/games/pocket-mayhem`, `/support`, `/privacy` and `/terms`. The approved public
support address is `ganeshbhat051@gmail.com`. The site presents recorded
gameplay, not an embedded playable game or an app-store release.

Keep fonts, artwork and video self-hosted; preserve the asset provenance and
font licenses. Label generated key art separately from actual gameplay
captures. Do not introduce analytics, advertising, accounts, forms or added
browser storage without accounting for their behavior in the policy and scope.

Policy content describes the current website and development preview. Do not
claim zero data collection: Firebase Hosting processes request IP addresses,
support messages contain sender-provided information, and native SDK behavior
still requires review before commercial app disclosures. Ads and purchases are
disabled in ordinary preview builds. Do not claim completed store/privacy
certification, an incorporated company, or an unconfirmed custom domain.

Run `npm run build` and `npm run check`, then inspect the pages in a browser.
Deployment uses `npm run deploy`, explicitly limited to Firebase Hosting in
project `mellowtock`. Verify public routes and policy links after deployment;
do not report deployment success from configuration or local build output.

Never commit signing keys, passwords, purchase receipts, account-verification
documents or service-account credentials. Production ads/purchases remain gated
on the documented real-store and server verification requirements.
