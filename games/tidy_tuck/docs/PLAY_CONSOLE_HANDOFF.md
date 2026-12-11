# Tidy Tuck — Play Console handoff

Current handoff, **11 December 2026**. The owner reports Tidy Tuck is in
testing/review on the restored personal developer account, but the exact track,
uploaded version, review state and public availability have not been confirmed.
The old “nothing created/uploaded” statement was a 10 December snapshot.

Source **1.0.1+2** contains the completed [review fixes](REVIEW_2026-12-11.md),
with 58 Flutter tests, 18 Python checks and analyzer passing. Its signed ad-free
AAB/APK pass release checks; the APK passes nine native smoke checks on API 36 /
16 KiB pages and a +1→+2 saved-progress/draft upgrade check. Physical-phone testing
and Play upload were not performed for this patch. Check
[release acceptance](RELEASE_ACCEPTANCE.md) for exact artifacts before an upload.
Do not recreate the app or
repeat an existing submission without first inspecting Console.

## Identity

| Field | Value |
| --- | --- |
| Developer name | MellowtockGames |
| App name | **Tidy Tuck: Cosy Packing Puzzle** (30 characters) |
| Package | `com.mellowtock.games.tidytuck` (permanent once uploaded) |
| Patch candidate | `1.0.1+2`, signed **ad-free** mode; release/native/upgrade checks passed locally |
| Preserved earlier candidate | `1.0.0+1`, archived under `build/releases/ad-free-v1/` |
| Default language | English (United States) |
| App or game / Category | Game / Puzzle |
| Free or paid | Free |
| Contains ads | No (1.0) |
| In-app purchases | No (1.0) |
| Support email | ganeshbhat051@gmail.com |
| Website | https://mellowtock.web.app/games/tidy-tuck |
| Privacy policy | https://mellowtock.web.app/privacy |

## Files to upload

The table gives the checked +2 artifact and prepared asset locations, not proof
of a Play upload or approval. New +2 output uses `build/releases/ad-free/`;
the archived +1 bytes stay in `build/releases/ad-free-v1/`. Compare the package,
version and canonical hash record before choosing a file. Existing store images
retain their original browser-capture provenance.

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

## Continue from the actual Console state

1. **Find the existing app** by package `com.mellowtock.games.tidytuck`. Record its
   actual track, highest used version code, review status and any requested
   changes. If an app has not in fact been created, use Create app → name,
   English (US), Game, Free, and the required declarations. The owner report
   alone does not identify which of those steps has already happened.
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
4. **Store settings**: Game, Puzzle. Confirm Tidy Tuck's actual selected
   countries/regions against the owner's intended distribution. The exact list
   has not been captured in this handoff; another game's country count is not
   evidence of Tidy Tuck's selections.
5. **Testing → Internal testing**, if a test release is needed: reuse the existing
   app/track. Upload the +2 AAB only after its build checks and version availability
   are confirmed; a changed binary cannot reuse an already consumed version code.
   Add your own Google account as a tester, install from the Play link on a real
   phone and play the first three boxes. Record what you saw in
   [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md).
6. **Production**: inspect the current submission before changing it. When a
   tested update is ready and a production change is intended, select/promote
   that same accepted artifact instead of rebuilding it. Use appropriate release
   notes and the publishing controls actually offered by Console. An owner report
   of “review” is not proof that this patch is already submitted or approved.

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
- Privacy policy and Terms open directly. Support email uses a local grown-up
  maths check, which is not verified age or parental consent.
