# Tidy Tuck — Play Console handoff

Everything needed to publish the **ad-free 1.0** on Google Play from the same
restored personal developer account that published Pocket Mayhem. Nothing in
this list has been done in Play Console yet (10 December 2026).

## Identity

| Field | Value |
| --- | --- |
| Developer name | MellowtockGames |
| App name | **Tidy Tuck: Cosy Packing Puzzle** (30 characters) |
| Package | `com.mellowtock.games.tidytuck` (permanent once uploaded) |
| First build | `1.0.0+1`, signed **ad-free** mode |
| Default language | English (United States) |
| App or game / Category | Game / Puzzle |
| Free or paid | Free |
| Contains ads | No (1.0) |
| In-app purchases | No (1.0) |
| Support email | ganeshbhat051@gmail.com |
| Website | https://mellowtock.web.app/games/tidy-tuck |
| Privacy policy | https://mellowtock.web.app/privacy |

## Files to upload

| What | File |
| --- | --- |
| App bundle | `build/releases/ad-free/tidy-tuck-ad-free.aab` (hash in [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md)) |
| App icon (512 × 512) | `docs/store/icon-512.png` |
| Feature graphic (1024 × 500) | `docs/store/feature-graphic.png` |
| Phone screenshots (1080 × 1920) | `docs/store/screenshot-1-kitchen.png` … `screenshot-8-room.png` |
| Short description | `docs/store/short-description.txt` |
| Full description | `docs/store/full-description-launch.txt` |
| Release notes | `docs/store/release-notes-launch.txt` |

The upload key is private and lives outside Git at
`~/.mellowtock/signing/tidy-tuck-upload.jks` (password in the file next to it,
and `android/key.properties`, which is ignored). **Back up that folder now.**
It is a different key from Pocket Mayhem's. Use Play App Signing (the default):
Google holds the app-signing key and this file is only the upload key.

## Steps

1. **Create app** → name, English (US), Game, Free. Accept the declarations.
2. **App content** (Policy → App content):
   - **Privacy policy**: https://mellowtock.web.app/privacy
   - **Ads**: "No, my app does not contain ads" (1.0 only).
   - **App access**: All functionality is available without special access.
   - **Content rating**: IARC questionnaire, category *Game*. Answer "No" to
     violence, fear, sexuality, language, controlled substances, gambling,
     user interaction/chat, sharing location and digital purchases. The expected
     result is the lowest rating (for example PEGI 3, ESRB Everyone).
   - **Target audience and content**: select age groups **5 & under? No.**
     Select **6–8, 9–12, 13–15, 16–17 and 18+** (the owner chose "all ages
     including children"; "5 & under" is not selected because the game is not
     designed for pre-school children). Answer that the app could appeal to
     children. This puts the app in the **Families** program.
   - **Data safety**: "No data collected" and "No data shared" for 1.0. The
     app has no accounts, analytics or ads, and progress stays on the device.
     (Re-do this form before any monetised update; see
     [MONETIZATION_PLAN.md §10](MONETIZATION_PLAN.md).)
   - **Government apps, financial features, health**: not applicable.
   - **Families policy**: confirm the declarations. No ads SDK is active in 1.0.
3. **Store presence → Main store listing**: paste the title, short and full
   descriptions; upload icon, feature graphic and the 8 screenshots. Category
   Puzzle; tags such as *Puzzle*, *Casual*, *Relaxing*, *Logic*.
   Contact email ganeshbhat051@gmail.com, website as above.
4. **Store settings**: Game, Puzzle. Countries: the same list as Pocket Mayhem
   (178 countries/regions) unless you want fewer.
5. **Testing → Internal testing**: create a release, upload the AAB, add your
   own Google account as a tester, install from the Play link on a real phone
   and play the first three boxes. Record what you saw in
   [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md).
6. **Production**: promote the same release (don't rebuild), paste the release
   notes, roll out to 100% (or 20% first), and send for review.

## After approval

- Update the website game page and root README with the real Play link only
  after opening the public listing yourself.
- Then follow [MONETIZATION_PLAN.md §9](MONETIZATION_PLAN.md) for the 1.1
  update with ads and Remove Ads. Every later upload needs a higher version
  code (`1.0.1+2`, `1.1.0+3`, …) in `pubspec.yaml`.

## Policy notes for reviewers

- No ads, no purchases, no accounts, no analytics, no network features in 1.0.
- Native AdMob and Play Billing libraries are packaged (they are switched off
  by build settings), and the manifest removes `AD_ID` and Privacy Sandbox
  permissions. If a reviewer asks, the release build mode is recorded in
  `build/releases/ad-free/manifest.json`.
- External links (privacy, terms, email) sit behind a grown-up maths check.
