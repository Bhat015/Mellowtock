# MellowtockGames website

[![MellowtockGames studio homepage](docs/media/studio.webp)](https://mellowtock.web.app/)

Actual desktop website capture, 10 December 2026. The hero uses Pocket Mayhem's
workshop artwork; the game page contains the actual gameplay footage.

A small, static studio website for MellowtockGames and the current Pocket
Mayhem preview. It contains the studio profile, a game page, support details,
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

## Public locations

The configured Firebase project and Hosting site are both `mellowtock`.
The website was first deployed on 9 December 2026. These public routes were
checked over HTTPS after deployment:

| Page | URL |
| --- | --- |
| Studio | <https://mellowtock.web.app/> |
| Pocket Mayhem | <https://mellowtock.web.app/games/pocket-mayhem> |
| Support | <https://mellowtock.web.app/support> |
| Privacy Policy | <https://mellowtock.web.app/privacy> |
| Terms | <https://mellowtock.web.app/terms> |

The approved public support address is **ganeshbhat051@gmail.com**. A custom
domain purchase or connection is not yet confirmed; `mellowtock.web.app` is the
configured canonical origin.

The owner completed website verification in Search Console and Play Console on
9 December 2026. The Google Search Console HTML verification tag remains in the
generated HTML head. Keep it in `src/site.mjs` and future deployments to preserve
the verification method. The older Play developer account is now restored and
selected for publication. Website ownership must also be associated with that
account through Search Console; the existing verified website is reusable.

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

Source lives in `src/`; static resources live in `public/`. The build writes
`dist/`. Edit source files and rebuild rather than editing generated output.
The shared origin, public email and site metadata are in `src/site.mjs`; policy
content is in `src/legal.mjs`.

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
`node tools/capture.mjs` from `apps/website`. It reuses the game's installed
Playwright tooling and Chromium plus `cwebp`. The script checks all five public
pages at 390px and 1440px, video playback, keyboard focus, horizontal overflow,
external requests and added storage. Its report is in `docs/media/capture.json`;
mobile review images stay in ignored `artifacts/`.


## Policy scope and release checks

The current notices describe this informational website and Pocket Mayhem's
ad-free app, including the 1.0.0+5 launch candidate and planned first public
release. They must be maintained as the product changes and are not a
certification of legal or store compliance.
MellowtockGames is the publisher's brand; no incorporated company is claimed.

The preview has 144 campaign puzzles, six worlds and 30 separate daily puzzles.
Android store acceptance and the later iOS release remain pending. The intended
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
- Check that local links, contact email, artwork labels and the five public
  routes work, and that unknown routes return the intended not-found page.
- Inspect browser requests and storage. Keep fonts and media self-hosted and
  update disclosures before adding third-party embeds, analytics or forms.
- Review policy accuracy, contact details and effective date. Do not describe
  unfinished features, enabled purchases, store availability or legal-company
  status as facts.
- After deployment, verify public HTTPS responses, security headers, video
  playback and policy access without sign-in or geographic restrictions.

Before using this policy for an app-store release, match it to the actual
native build and store Data safety answers, and add a working link inside the
app. Review SDK data collection, consent, audience classification and purchase
handling before enabling commercial features. Google requires an accessible
privacy policy even for apps that collect no personal or sensitive data:
[Google Play User Data policy](https://support.google.com/googleplay/android-developer/answer/10144311).

The current policy records the ages 6+ family audience and ad-free first-release
plan. Local age selection and universal child-directed ad treatment are described
only for separate advertising-test builds. Later advertising or purchases require
updated disclosures and acceptance checks; no store or legal certification is
claimed.
