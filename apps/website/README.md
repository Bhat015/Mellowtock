# MellowtockGames website

[![MellowtockGames studio homepage](docs/media/studio.webp)](https://mellowtock.web.app/)

Actual desktop website capture, 10 December 2026. The hero uses Pocket Mayhem's
workshop artwork; the game page contains the actual gameplay footage.

A small, static studio website for MellowtockGames and Pocket Mayhem. It
contains the studio profile, a game page, support details,
privacy policy and terms. The game page shows recorded gameplay; it does not
embed a playable browser build or offer an app-store download.

The site builds with **Node.js 20 or newer**, using Node's built-in modules and
no npm dependencies. Fonts, screenshots, artwork and video are served from the
same site. There are no website accounts, forms, analytics, advertising trackers
or added browser-storage features.

The exact public publisher name is **MellowtockGames**. Pocket Mayhem is being
prepared for players ages **6 and up**. Its first public Android release will be
ad-free with no in-app purchases; it is not yet available in app stores. Ads and
an optional remove-ads purchase are deferred to a possible later update.

## Current publication state

The **website is live**. The owner's Play Console screenshot on 10 December 2026
shows Pocket Mayhem **1.0.0, build 5, Production: In review**, with distribution
configured for **178 countries/regions**, under the restored older personal
developer account. The package is `com.mellowtock.games.pocketmayhem`.
This confirms submission, not approval or public availability. No public Play
listing URL has been verified. Keep the game's unreleased wording and do not add
a download button until the actual public listing and release status are checked.

For successor agents, start with [AGENTS.md](AGENTS.md), the repository
[project handoff](../../docs/PROJECT_HANDOFF.md) and
[decision record](../../docs/DECISIONS.md). Game implementation and release evidence
belong under [Pocket Mayhem](../../games/pocket_mayhem/README.md); this site does not
build, sign or publish the Android app.

On **11 December 2026**, a Hosting-only policy correction replaced Tidy Tuck's
future no-age-screen advertising promise with an explicit requirement to address
age screening and child safeguards before monetization. Ad-free disclosures
remain current; no ads, purchases or store-download link were enabled. All six
public pages and app-ads.txt were checked over HTTPS against the built files.

The 14 December Hosting release adds the Pocket Mayhem Android billing-test
purchase, restoration and data-retention disclosures to the public privacy policy
and terms. All six live HTML routes and `app-ads.txt` matched the build. The
purchase section and terms rendered at 390px and 1440px.

## Public locations

The configured Firebase project and Hosting site are both `mellowtock`.
The website was first deployed on 9 December 2026. These public routes were
checked over HTTPS after deployment:

| Page | URL |
| --- | --- |
| Studio | <https://mellowtock.web.app/> |
| Pocket Mayhem | <https://mellowtock.web.app/games/pocket-mayhem> |
| Tidy Tuck (added 10 December 2026) | <https://mellowtock.web.app/games/tidy-tuck> |
| Support | <https://mellowtock.web.app/support> |
| Privacy Policy | <https://mellowtock.web.app/privacy> |
| Terms | <https://mellowtock.web.app/terms> |

The approved public support address is **ganeshbhat051@gmail.com**. A custom
domain purchase or connection is not yet confirmed; `mellowtock.web.app` is the
configured canonical origin.

The owner completed website verification in Search Console and the then-used
Play Console account on 9 December 2026. The Google Search Console HTML
verification tag remains in the generated HTML head. Keep the exact value in
`src/site.mjs` and future deployments to preserve that verification method.
Association with the restored older Play account has not been separately
confirmed in this website handoff. Do not describe that association as completed
or automatically as a publishing blocker. If Console requests it, the existing
Search Console owner can approve a request from the restored Play account;
the website and Firebase project do not need to move between Google accounts.

## Advertising seller declaration

`public/app-ads.txt` contains the exact personalized AdMob seller line supplied
by the owner for publisher `pub-6377179369797212`. The build copies it to
`/app-ads.txt`, served as plain text at the root of this website. It authorizes
Google to sell the publisher's app ad inventory; it does not add advertising or
tracking to this website, or enable production ads in the game.

AdMob discovery also requires `https://mellowtock.web.app/` in each app's public
store-listing website field. The verified private Play account website field
does not replace that listing field. File publication alone does not confirm
AdMob app verification or readiness approval. The owner confirmed on 9 December 2026 that AdMob payments are complete,
high-engagement ads are off and the consent message is saved as a draft. The
Android app and interstitial IDs are recorded. Store linkage, app-ads.txt
verification, app readiness, consent-message configuration and purchase-service
acceptance are deferred until work on a later monetized update. They do not block
the planned ad-free release. Keep the seller file available without implying that
advertising is enabled or approved.
See [Google's app-ads.txt setup instructions](https://support.google.com/admob/answer/9363762).

## Architecture and edit locations

This is a static multi-page site, not a Flutter web build, SPA or backend service.
The builder combines a shared HTML layout, page bodies and trusted, locally
authored policy sections, then copies public assets into `dist/`.

| Source | Responsibility |
| --- | --- |
| `src/site.mjs` | Canonical origin, exact publisher name, approved email and Search Console verification value. |
| `src/layout.html` | Shared head, header, navigation and footer. |
| `src/home.html`, `game.html`, `support.html`, `not-found.html` | Individual page bodies. |
| `src/legal.mjs` | Policy effective date and privacy/terms section arrays; paragraph strings may contain trusted HTML. |
| `tools/build.mjs` | Route catalog, page titles/descriptions, policy rendering, sitemap and robots generation. |
| `public/styles.css`, `public/site.js` | Responsive styling and browser interactions. |
| `public/assets/` | Self-hosted fonts, artwork, screenshots, video and provenance. |
| `public/app-ads.txt` | Owner-supplied advertising seller declaration; keep separate from website tracking. |
| `tools/serve.mjs`, `tools/check.mjs`, `tools/capture.mjs` | Local HTTP preview, static/HTTP checks and browser inspection/captures. |
| `firebase.json`, `.firebaserc` | Hosting site/project, public directory, clean URLs, headers and caching. |

`site.mjs` is not a universal text replacement: names and contact copy also appear
in the layout, page bodies, legal text and builder metadata. For a brand or release
change, search those sources together. Preserve the exact spelling
**MellowtockGames** in visible copy, accessibility labels, titles and social metadata.

`dist/`, `.firebase/` and `artifacts/` are generated or local outputs. Do not edit
`dist/` as source or publish ignored local artifacts as repository downloads.
Repository screenshots in `docs/media/` are intentional committed assets.

## Build and preview

From the repository root:

```sh
cd apps/website
node --version
npm run build
npm run check
npm run preview
```

Open the local URL printed by the preview server. `npm run dev` builds the site
and starts that server in one command. After changing source files, rebuild to
refresh the generated pages. There is no dependency-install step for the site.
The default preview address is `http://127.0.0.1:4173`; `PORT` can choose a different
port. The server binds to loopback. Neither preview command watches source files.

Source lives in `src/`; static resources live in `public/`. The build writes
`dist/`. Edit source files and rebuild rather than editing generated output.
The shared origin, public email and site metadata are in `src/site.mjs`; policy
content is in `src/legal.mjs`.

`npm run check` requires an existing build. It checks the seven generated HTML
pages, internal assets/anchors, unique IDs, canonical URLs, verification and
contact metadata, sitemap and robots references. It also starts an ephemeral
local server to check clean routes, 404 handling, HEAD responses, font MIME type
and video byte ranges. Passing it is not browser inspection or proof of deployment.

## Deploy to Firebase Hosting

Deployment uses the Firebase CLI and an authenticated account with access to
the existing `mellowtock` project. The CLI is a deployment tool, not a website
runtime dependency. If it is not already installed, follow the
[official Firebase CLI setup](https://firebase.google.com/docs/cli#setup_update_cli)
and sign in with `firebase login`.

From `apps/website`:

```sh
firebase --version
npm run deploy
```

The deploy script builds, checks, and runs:

```sh
firebase deploy --only hosting --project mellowtock
```

`firebase.json` selects Hosting site `mellowtock`, serves `dist/`, and configures
clean URLs, security headers and caching. Deployment is explicitly limited to
Hosting. Keep credentials and CLI tokens outside this repository.

After a successful deploy, fetch the six public routes over HTTPS and inspect
the rendered pages. Confirm the current copy, policy links, support `mailto:`,
verification tag, canonical URLs and security headers, then check video playback
and `/app-ads.txt`. Compare critical live HTML with `dist/` if there is any doubt
about stale content. A CLI success message alone does not establish the intended
content is live. Do not broaden this command to Functions, Firestore or other
Firebase services.

## Assets and provenance

The site reuses committed Pocket Mayhem assets. Workshop and mascot artwork
are generated key art; screenshots and the video are actual browser-preview
captures. They must not be presented as Android or iOS device footage. The video is a short silent capture; exact timings are recorded in the game's
`docs/media/capture.json`. No new gameplay is simulated by the website.

Fredoka and DM Sans are self-hosted, with their SIL Open Font License files
distributed alongside them. See the complete
[website asset provenance](public/assets/README.md),
[game art direction](../../games/pocket_mayhem/docs/ART_DIRECTION.md), and
[capture provenance](../../games/pocket_mayhem/docs/media/PROVENANCE.md).

The optimized exports are committed, so normal builds do not require an image
tool. To regenerate them from committed game assets, install `cwebp` separately
if needed and run this command from the repository root:

```sh
bash apps/website/tools/prepare_assets.sh
```

That script downloads nothing and only regenerates the named website assets.

To refresh the actual website README capture, start `npm run preview`, then run
`node tools/capture.mjs` from `apps/website`. This is a separate verification
dependency: it reuses Playwright from `games/pocket_mayhem/tools/browser`, an
installed Chromium-family browser and `cwebp`. On a fresh checkout, install the
locked browser tooling with `npm ci --prefix ../../games/pocket_mayhem/tools/browser`
from this directory if needed; normal site builds do not require it. The script
defaults to the installed macOS Brave executable. Set `POCKET_MAYHEM_BROWSER` to
another installed browser executable and `MELLOWTOCK_PREVIEW_URL` when using a
different preview address. It does not download a browser.

The script checks the original five public
pages at 390px and 1440px, video playback, keyboard focus, horizontal overflow,
external requests and added storage. Its report is in `docs/media/capture.json`;
it also rewrites the README image `docs/media/studio.webp`. Mobile review images
stay in ignored `artifacts/`. Inspect captures yourself, including lazy-loaded
images. For header or layout changes, also check 320px, large text, menu focus and
reduced-motion behavior; the standard capture is not a full accessibility audit.


## Policy scope and release checks

The current notices describe this informational website and Pocket Mayhem's
ad-free app, including the 1.0.0+5 launch candidate and planned first public
release. They must be maintained as the product changes and are not a
certification of legal or store compliance.
MellowtockGames is the publisher's brand; no incorporated company is claimed.

The preview has 144 campaign puzzles, six worlds and 30 separate daily puzzles.
Android Production review and the later iOS release remain pending. The intended
audience is ages 6 and up, including children and families. The first public
release will have no ads or in-app purchases, and its ordinary interface will
not show age-selection, advertising-privacy or purchase controls. Native
third-party SDKs remain present, with their online features inactive. The
[ad-free data review](../../games/pocket_mayhem/docs/AD_FREE_DATA_REVIEW.md)
examined the +5 configuration, application call paths and native startup code;
it supports no off-device collection or sharing through this app. This was a
source and native-startup audit, not a runtime packet capture. Keep the policy
and store answers matched to the submitted artifact, and repeat the assessment
when configuration or dependencies change. The game has no MellowtockGames
account or cloud-save backend.
Android automatic app backup is disabled; other device and browser features can
still affect local save retention.

Although the website adds no analytics trackers, Firebase Hosting processes
visitor IP addresses for abuse detection and usage analysis, retaining them
for a few months. Support email also contains the information senders provide.
The policy discloses these practices and provider processing outside India.
See [Firebase's privacy information](https://firebase.google.com/support/privacy).

Before publishing changes:

- Run `npm run build` and `npm run check`; inspect narrow and wide layouts,
  keyboard navigation, focus states, video controls and reduced-motion behavior.
- Check that local links, contact email, artwork labels and the six public
  routes work, and that unknown routes return the intended not-found page.
- Inspect browser requests and storage. Keep fonts and media self-hosted and
  update disclosures before adding third-party embeds, analytics or forms.
- Review policy accuracy, contact details and effective date. Do not describe
  unfinished features, enabled purchases, store availability or legal-company
  status as facts.
- After deployment, verify public HTTPS responses, security headers, video
  playback and policy access without sign-in or geographic restrictions.

Before using this policy for an app-store release, match it to the actual
native build and store Data safety answers, and preserve the working link inside
the app. Review SDK data collection, consent, audience classification and purchase
handling before enabling commercial features. Google requires an accessible
privacy policy even for apps that collect no personal or sensitive data:
[Google Play User Data policy](https://support.google.com/googleplay/android-developer/answer/10144311).

The current policy records the ages 6+ family audience and ad-free first-release
plan. Local age selection and universal child-directed ad treatment are described
only for separate advertising-test builds. Later advertising or purchases require
updated disclosures and acceptance checks; no store or legal certification is
claimed.
