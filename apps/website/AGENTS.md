# MellowtockGames website instructions

Read the repository [AGENTS.md](../../AGENTS.md), this directory's
[README.md](README.md), the [project handoff](../../docs/PROJECT_HANDOFF.md) and
[decision record](../../docs/DECISIONS.md) before changing the website. Keep one
Git repository at the monorepo root. Game implementation, signing and Play
release work belong in `games/pocket_mayhem`, under that game's instructions.

## Current state and identity

- The studio website is live at `https://mellowtock.web.app` on Firebase Hosting
  project/site `mellowtock`.
- The exact public publisher name is **MellowtockGames**, with no space. The owner
  selected it because the spaced name was unavailable. Keep it consistent in
  legal copy, titles, social metadata, accessibility labels, header and footer.
- The approved support address is `ganeshbhat051@gmail.com`. Preserve the origin,
  email and exact Search Console verification value in `src/site.mjs`.
- MellowtockGames is an individual's publisher brand based in India. Do not invent
  an incorporated company, legal name, address or custom domain. Purchase or
  connection of `mellowtock.com` remains unconfirmed.
- The owner screenshot on 10 December 2026 shows Pocket Mayhem 1.0.0 build 5 in
  **Production: In review**, configured for 178 countries/regions, on the restored
  older personal Play account. The package is `com.mellowtock.games.pocketmayhem`.
  Submission is confirmed; approval and a public Play listing URL are not.
- Keep the game marked unreleased until public availability is actually checked.
  Do not fabricate a store URL or turn a local APK into a public download link.
  The first release is ad-free with no in-app purchases, for players ages 6 and
  up, including children and families. Ads and Remove Ads are deferred.
- The existing website verification and HTML tag are established. Association
  specifically with the restored Play account is not independently confirmed
  here. Do not claim it completed or demand re-verification without a relevant
  Console task. Preserve the tag through rebuilds and deployments.

## Architecture and source ownership

The site uses Node.js 20+, built-in Node modules and no runtime npm dependencies.
It renders seven static HTML files: six public pages plus a not-found page. There
is no embedded playable game, account system, web form, analytics, tracker or
added browser storage. Recorded gameplay is media, not an interactive web build.

Edit `src/` and `public/`, then rebuild. Never treat generated `dist/` as source.

- `src/layout.html`: shared head, navigation, header and footer.
- `src/home.html`, `game.html` (Pocket Mayhem), `tidy-tuck.html`, `support.html`, `not-found.html`: page bodies.
- `src/site.mjs`: identity, origin, email and Search Console value.
- `src/legal.mjs`: effective date and privacy/terms section arrays. Paragraphs
  permit trusted local HTML; do not insert untrusted supplied HTML blindly.
- `tools/build.mjs`: page catalog, titles/descriptions, policy rendering, sitemap
  and robots output. Metadata must match the visible game facts.
- `public/styles.css` and `public/site.js`: layout and browser behavior.
- `public/assets/`: self-hosted media/fonts and their provenance/licenses.
- `public/app-ads.txt`: the owner's exact seller declaration, unrelated to site
  tracking and not proof that game advertising is enabled or approved.
- `firebase.json` and `.firebaserc`: Hosting-only configuration, project and site.

Changing `site.name` alone does not update every literal brand string. Search the
layout, bodies, legal text and build metadata together. Public URLs are `/`,
`/games/pocket-mayhem`, `/games/tidy-tuck`, `/support`, `/privacy` and `/terms`; preserve clean routes,
canonical URLs, policy access and the expected 404 behavior.

## Data and asset accuracy

Distinguish the website, support email and the exact ad-free native app:

- Firebase Hosting processes website request information, including IP addresses;
  voluntary support messages contain sender-provided information. Do not say the
  entire studio website and support operation collect no data.
- The reviewed ad-free Android build 1.0.0+5 has local saves and bundled media,
  with advertising, consent, billing and verifier calls inactive. The
  [ad-free data review](../../games/pocket_mayhem/docs/AD_FREE_DATA_REVIEW.md)
  supports no off-device personal-data collection/sharing through that app.
  Native SDK libraries remain included. This conclusion comes from source and
  native-startup review; do not call it a runtime packet trace or certification.
- Future monetization, SDK upgrades or network features require a new assessment
  and appropriate policy/store updates. Do not copy future ad-provider data flows
  into the current ad-free release as if they are active.
- The public privacy policy and terms also cover the internal Pocket Mayhem
  billing test as of 14 December. Keep the active purchase flow separately
  identified from the ad-free launch releases. Keep its build scope and current release status accurate.
  Review effective dates when policy meaning changes; preserve consumer rights
  and do not invent approvals or legal compliance guarantees.

Keep fonts, images and video self-hosted. Preserve Fredoka and DM Sans licenses
and `public/assets/README.md`. Generated workshop/mascot images are key art;
gameplay screenshots and clips are actual browser-preview captures. Do not
relabel them as Android or iOS device footage. No general open-source license has
been granted merely because the repository is public.

## Validation and browser inspection

Run from `apps/website` after implementation changes:

```sh
npm run build
npm run check
npm run preview
```

`preview` serves the built site at loopback port 4173 by default; `PORT` can change
it. `npm run dev` builds then serves. Neither command watches source changes.
The checker validates built HTML, links, metadata and local HTTP behavior; it
does not replace browser inspection or verify the live Hosting deployment.

The optional browser script is `node tools/capture.mjs`. It reuses the locked
Playwright tooling in `games/pocket_mayhem/tools/browser`, installed Brave by
default, and `cwebp`; it downloads no browser. Read the README for dependency and
environment overrides. It checks the original five routes at 390px/1440px, playback, focus,
overflow, external requests and storage, and **rewrites committed README media**
in `docs/media/`. Do not run it for a documentation-only task unless requested.

For visual changes, inspect actual captures and lazy-loaded images. Also check
320px, large text, menu/keyboard focus, video controls and reduced motion when
relevant. Keep the longer one-word publisher name readable without overflow.
Local extra evidence belongs in ignored `artifacts/`; do not describe it as
hosted or as verified behavior of a different game build.

## Deployment

The owner authorized work on and deployment of this existing studio website.
Proceed within the current task's scope; do not deploy when that task explicitly
limits work to documentation, local checks or review.

With the Firebase CLI authenticated to an account that can deploy Hosting:

```sh
npm run deploy
```

This builds, checks and runs only:

```sh
firebase deploy --only hosting --project mellowtock
```

Do not broaden the deployment to Functions, Firestore, purchase services or a
different Firebase project. Keep all credentials and tokens outside the repo.
Preserve security headers and same-origin media restrictions in `firebase.json`.

After deployment, check real HTTPS responses and rendered content for all six
public routes, policy/support links, `mailto:`, verification metadata, video and
`/app-ads.txt`. Match important live HTML to the built version if needed. Report
deployment as complete only after these public checks, not merely a local build
or CLI upload. Website publication never establishes Play approval or live ads.
