# Pocket Mayhem — Play Console handoff

The owner chose an **ad-free first public release**, with advertising and the
optional Remove Ads purchase deferred to a later update. The publishing account
is the restored 2020/2021 personal Play account: identity verification succeeded
on 10 December 2026 and account Policy status reports no issues. Leave its older
apps and the newer account's draft untouched. No app transfer is needed.

**Current evidence, 10 December 2026:** the owner's screenshot supplied after
commit `3065c6e` shows **Production 5 (1.0.0) — In review**, the exact package
below, **178 countries/regions**, **0 installs**, and a temporary package-based
unreviewed name. App creation, accepted upload and production review are confirmed.
Approval/public availability, an internal-test run, physical-device execution,
the individual country list and submitted form answers are not established by it.
See [release acceptance](RELEASE_ACCEPTANCE.md) for the canonical artifact record.

## Release identity and intended listing

| Field | Value |
| --- | --- |
| Developer display name | MellowtockGames |
| App title | Pocket Mayhem |
| Fresh Android package | `com.mellowtock.games.pocketmayhem` |
| Submitted launch build | `1.0.0+5`, signed `ad-free` mode; Production In review |
| Default language | English (United States) |
| Type / category | Game / Puzzle |
| Price | Free; no ads or purchases in the first release |
| Support email | `ganeshbhat051@gmail.com` |
| Website | https://mellowtock.web.app |
| Privacy policy | https://mellowtock.web.app/privacy |
| Terms | https://mellowtock.web.app/terms |
| Support | https://mellowtock.web.app/support |

The package is implemented in Android and the future purchase verifier, and Play
has accepted its Production release. It is separate from the newer
account's `com.mellowtock.pocketmayhem` draft and does not inherit that app's
purchases or Android local storage. Keep the existing private upload key. The
verified publisher's legal name remains the individual owner's name;
MellowtockGames is the selected public brand. The intended app title remains
Pocket Mayhem; the screenshot's temporary name does not replace that decision.

## Continue from the submitted release

1. Monitor Publishing overview and Production for the existing release. Record
   any review message, rejection, approval or public listing as new evidence;
   do not claim the app is downloadable until that is observed.
2. Preserve the submitted +5 artifacts, manifest and private upload key. Do not
   recreate the app, switch packages or rebuild/re-upload code 5 merely to repeat
   setup. If a correction needs a changed binary, use **code 6 or higher** and
   validate that new build. Listing-only corrections do not themselves require
   an app rebuild.
3. Retain real-phone and Play-installed gameplay checks. Their execution and any
   internal-track test are still unconfirmed. If setting up an internal track,
   select the existing accepted artifact from Play's library where available;
   keep track membership and actual installation evidence separate.
4. When needed, inspect and record the exact country list and submitted App
   content answers. The count of 178 does not identify individual regions, and
   this guide's recommended answers are not proof of selections in Console.

No AdMob, purchase-product or backend task blocks this ad-free submission.

## Setup reference — not a list of unfinished tasks

The following preserves the original setup guidance and intended declarations.
The app and production release have now been created. The recommended internal
testing route below is **not** a claim that internal testing happened. Do not
repeat completed steps simply because they remain in this reference.

1. **Change the public developer name.** Sign in as the account owner. Open
   Manage account → Account details → About you → Developer name, enter
   `MellowtockGames`, and save. Google reviews name changes. This changes the
   public brand across this account's apps; it does not change legal identity.
   [Official account instructions](https://support.google.com/googleplay/android-developer/answer/13634081?hl=en).
2. **Check contact details and the website.** Complete any actual contact
   verification prompts using accurate details. Use `https://mellowtock.web.app/`
   for the website. If Console requests verification, send an association request
   from this account; the existing Search Console owner can approve it using
   their Google login or Search Console → Settings → Associations. No Firebase
   transfer or replacement HTML verification tag is needed. Review any trader
   declaration against actual intended activity, rather than assuming a personal
   account is automatically non-trader.
   [Website association](https://support.google.com/googleplay/android-developer/answer/13205715).
3. **Create the fresh app.** Choose Create app → Pocket Mayhem → English (United
   States) → Game → Free. Read and accept the required declarations and Play App
   Signing terms. If the form asks for a package name, enter exactly
   `com.mellowtock.games.pocketmayhem`; the uploaded bundle must match it. Use
   `ganeshbhat051@gmail.com` for the contact email. Do not change or delete the
   newer account's draft.
   [Create-app instructions](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en).
4. **Internal testing, if needed for quality checks.** Open Test and release →
   Testing → Internal testing → Create release. Select the already accepted
   bundle from the library; do not upload a different binary with code 5.
   Confirm **com.mellowtock.games.pocketmayhem**, **version code 5**, and
   **version name 1.0.0**. Read and resolve actual upload errors. Use
   `docs/store/release-notes-launch.txt`, save and review the release, then roll
   it out to the internal track. First publication may require review.
5. **Install through Play and check a real phone.** Add your testing Google
   account and any trusted testers in the track's Testers tab. Open the opt-in
   link with an eligible account, join, then install from Play. Check controls,
   actual wins and failures, sound/haptics, background/resume, restart/save,
   small-screen readability and offline play. No purchase or ad setup is needed
   for this build. Internal testing is our quality check, not a 14-day gate.
6. **Complete the store listing.** Use category Puzzle, the icon/feature graphic
   and actual screenshots in `docs/store/`, `short-description.txt`, and
   **full-description-launch.txt**. Avoid the testing-only and future commercial
   descriptions for this public release. Under Grow users → Store presence →
   Store settings → Store listing contact details, add the support email and
   website above. This is the public app contact website, separate from private
   developer-account website verification.
7. **Complete App content.** Open Monitor and improve → Policy and programs →
   App content, and finish each applicable dashboard task. For the first release:
   - Ads: **No**, because this release displays no advertisements.
   - App access: core gameplay is accessible without an account or login.
   - Privacy policy: use the exact `/privacy` URL above.
   - Target audience: the owner confirmed ages 6 and up. Select **6–8, 9–12,
     13–15, 16–17, and 18 and over**. Leave **5 and under** unselected. Children
     and families are included; content rating is a separate questionnaire.
   - Content rating: answer IARC's questionnaire from the actual game; use the
     ratings it produces, not an assumed Everyone/3+ label.
   - Advertising ID: the checked release manifest removes AD_ID and the three
     Android Ad Services permissions. Keep answers consistent with the exact
     uploaded artifact and actual SDK behavior.
   - Data safety: for this exact ad-free build, select **No** to collecting or
     sharing the required user-data types. The code/native-startup audit found no
     active SDK initialization or app transmission path; gameplay stays local.
     This conclusion is specific to +5 ad-free, not a claim based only on flags
     or permissions. See [the data review](AD_FREE_DATA_REVIEW.md). No player
     accounts are created; if asked, select that the app does not allow account
     creation. Production needs the form even though internal-only testing is exempt.
   - If shown: Government app **No**; financial features **none**; health features
     **none**. Answer other declarations from their actual wording; do not select
     a generic Yes or No for unrelated questions.
   [App content](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en),
   [Data safety scope](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en).
8. **Production submission is now recorded.** Version 5 (1.0.0) is In review;
   monitor that existing submission instead of creating a duplicate release.
   The prepared launch notes are in `docs/store/release-notes-launch.txt`.
   Review any actual Console errors or warnings. Google says managed publishing
   cannot be used for an app's first
   publication; expect approved first-release changes to publish automatically.
   Google still reviews the app, so an upload is not a promise of same-day
   publication. [Publishing controls](https://support.google.com/googleplay/android-developer/answer/9859654?hl=en).

The special **12-testers/14-day** eligibility requirement applies to personal
accounts created after 13 November 2023. This restored account predates that
cutoff; creating a fresh app does not change its account creation date. Follow
any actual tasks shown in its Console, and retain normal release quality checks.
[Official testing scope](https://support.google.com/googleplay/android-developer/answer/14151465).

## Exact artifacts and validation

The submitted +5 build is already prepared; do not run a rebuild merely to resume
this handoff. For a future changed version, bump its code to at least 6 and build
from `games/pocket_mayhem` with:

```sh
bash tools/build_release.sh ad-free
```

The upload is `build/releases/ad-free/pocket-mayhem-ad-free.aab`. The sibling APK
is for direct device checks, and `manifest.json` records package, version and
SHA-256 hashes. These files are local and ignored by Git; GitHub does not host
them as downloads. Use [release acceptance](RELEASE_ACCEPTANCE.md) for the actual
checks and remaining gaps. The ad-free mode enforces both ad flags off and no
purchase-verification URL. It has no Remove Ads sales, restore entry, or
advertising age-choice UI; ordinary privacy/terms/support remain available.

The native ads and billing plugin dependencies are still packaged. They are
inactive in the audited ad-free startup path; SDK presence alone does not mean
collection occurs. The [data review](AD_FREE_DATA_REVIEW.md) records the evidence
and limits. Future commercial controls stay in source but are inactive for launch. The earlier +4 preview was separately tested; it is not the
+5 launch artifact. Keep version and hash provenance when recording acceptance.

## Later update: advertising and optional Remove Ads

**11 December:** work is now authorized on source 1.1.0+6; follow
[NEXT_RELEASE.md](NEXT_RELEASE.md) for the current configuration and acceptance
sequence. +5 remains the submitted ad-free release; no further store upload or
live monetization is implied by preparing the next build.


None of these steps blocks the ad-free first release:

1. Link the publicly discoverable new Play listing to the existing AdMob Pocket
   Mayhem Android record using Apps → Pocket Mayhem → App settings → Add store.
   Keep the existing AdMob app and interstitial IDs. The app's public store
   website enables discovery of the already-hosted `/app-ads.txt`; reachability
   alone is not seller verification or app-readiness approval. Complete AdMob
   review and applicable consent-message configuration.
   [AdMob store linkage](https://support.google.com/admob/answer/10037806?hl=en).
2. Complete Play merchant/payment setup and create the one-time product
   **pocket_mayhem_remove_ads**, name **Remove Ads**, description
   **Permanently removes automatic ads from Pocket Mayhem.** Add one Buy option
   (suggested ID `buy`), regional prices and countries, and activate it. Keep the
   sole option backward compatible. No rental, consumable or multi-quantity
   product is intended. The working price proposal is ₹149 / US$2.99, subject to
   owner confirmation and regional pricing. AdMob payment setup is separate.
   [One-time products](https://support.google.com/googleplay/android-developer/answer/16430488?hl=en).
3. Enable Blaze when ready for cloud purchase verification, and follow the
   [backend runbook](../../../services/purchase_verifier/README.md). Provision the
   restricted runtime service account, Firestore ledger and authenticated RTDN
   notifications. Grant that identity only the fresh app's **View financial
   data** and **Manage orders and subscriptions** permissions in Play. Hosting
   the studio website did not deploy this service. Never put private credentials
   in the app or repository.
4. Add test accounts both to Internal testing and License testing. Build
   `billing-test` against the actual deployed verifier. Track membership alone
   does not make purchases free. Confirm test payment labels and successful
   purchase, pending/cancelled payment, acknowledgement, restore/reinstall and
   refund revocation using the [acceptance runbook](../../../services/purchase_verifier/ACCEPTANCE.md).
   [Official billing tests](https://developer.android.com/google/play/billing/test).
5. Test family-safe interstitials and consent with the real app configuration,
   preserve no banners and the conservative completion/time/session caps, update
   privacy/Data safety and the Contains ads declaration, and build the monetized
   update with a higher version code. Use commercial listing copy only with that
   enabled and accepted update. Do not sell Remove Ads in the ad-free first release.

## Private signing backup

Keep the upload keystore, alias and passwords in a private backup outside Git.
The current key is under `~/.mellowtock/signing/`; local `android/key.properties`
is ignored. Never attach keys or receipts to a public issue or commit. Retain
Google Play App Signing records associated with the accepted upload.
