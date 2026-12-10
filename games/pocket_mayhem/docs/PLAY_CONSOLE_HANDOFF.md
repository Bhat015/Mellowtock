# Pocket Mayhem — Play Console handoff

Handoff for source version **1.0.0+3**. A Play draft exists on the newly created
account. The owner's older 2020/2021 account is awaiting identity review after
its profile/apps were removed for verification. Its restoration and publishing
access are not yet confirmed. Store acceptance and Google review remain
separate from building the software.

## Current build identity and account decision

| Field | Value |
| --- | --- |
| Developer display name | Mellowtock Games |
| App title | Pocket Mayhem |
| Current package/application ID | `com.mellowtock.pocketmayhem` |
| Default language | English (United States) |
| App or game | Game |
| Category | Puzzle |
| Price | Free, with an optional one-time Remove Ads purchase |
| Contact | `ganeshbhat051@gmail.com` |
| Website | https://mellowtock.web.app |
| Privacy policy | https://mellowtock.web.app/privacy |
| Terms | https://mellowtock.web.app/terms |
| Support | https://mellowtock.web.app/support |

The old development package `com.pocketmayhem.pocket_mayhem` was never published.
Its separate Android app sandbox does not automatically migrate to the final
package. Within the final package, save-format migration preserves the first 24
puzzle IDs, completed progress and draft arrangements.

The proposed alternative is to create a fresh app with a new package on the
older account **after it is restored**, rather than transfer the existing draft.
No replacement package has been selected or applied. First confirm the account
is permitted to publish, then update the app build, backend package allowlist,
Play product setup and AdMob store linkage together. A new package is a separate
app and does not inherit the draft's purchases or local app storage. Keep signing
material private; changing a package does not require regenerating the upload key.

## Listing copy

Short description:

> Build tiny biscuit contraptions. Tinker, roll, retry, and enjoy the mayhem.

Full description:

> A biscuit. A few clever changes. An unnecessarily brilliant machine.
>
> Pocket Mayhem is a cosy physics puzzle game about making small ideas work.
> Move a ramp, aim a fan or line up a spring, then press Let it roll. Watch your
> biscuit find its way through a tiny contraption and into the waiting bowl.
>
> Explore six worlds with 144 campaign puzzles, from a quiet workshop to a
> rooftop carnival. Later machines introduce bounce pads, conveyor belts,
> switches and timed shutters. Each world opens after 18 deliveries in the
> previous world, with extra routes waiting for curious tinkerers.
>
> Revisit selected machines for optional Craft and Remix objectives, collect
> biscuit styles, or try a daily puzzle from a separate 30-puzzle collection.
> The recent-challenge archive keeps missed days within reach.
>
> Play at your own pace. Retries and hints are free, there are no energy timers,
> and the campaign works offline. Progress saves on your device. Separate sound,
> music, vibration and reduced-motion settings help make it your little escape.
>
> The commercial version includes occasional ads at eligible breaks between
> new campaign completions. A one-time purchase removes automatic ads. No ads
> interrupt an attempt, retry or daily challenge.
>
> Made by Mellowtock Games. A little tinkering goes a long way.

Use this commercial copy only with the final configured commercial build. The
signed preview has ads and purchases disabled; its store test notes must say so.
Artwork and footage must depict the shipped build. Mastery exists only where a
validated optional goal is authored; do not advertise 432 goals or infinite levels.
Do not promise an 8–12-hour duration until player sessions establish it.

## Start with the testing build

The signed **1.0.0+3 preview** artifact is built and passes native checks. Rebuild
it using `bash tools/build_release.sh preview` when necessary. Its separate output is
`build/releases/preview/pocket-mayhem-preview.aab`; keep the adjacent manifest
with its package, version and hashes. The matching APK passes gameplay smoke
testing on an API 36 emulator with verified 16,384-byte pages: launch,
pause/resume, actual delivery, failure/retry and saved progress after relaunch.
Signature, ZIP and packaged 64-bit native-library alignment checks also pass.
See [implementation evidence](IMPLEMENTATION_STATUS.md#verification-evidence)
for the exact accepted hashes. Physical-device and real Play billing acceptance
remain separate. The
[testing submission pack](store/README.md#testing-submission-pack) contains copy,
release notes, an invitation template and an empty feedback log. Its listing
correctly says ads and sales are disabled. The commercial listing above is for
the later enabled build.

Before closed-track submission, complete the children's/families audience and
SDK/data-disclosure review. The native ads SDK and initialization provider remain
present despite the Dart feature flags being off; app measurement is delayed.
The source manifest removes advertising-ID and Android Ad Services permissions,
and the release checker requires their absence in the merged manifest. Do not
equate disabled requests or permission removal with proof of zero SDK data
transmission. Closed testing requires Data safety; an app exclusively on internal
testing is exempt. [Official Data safety scope](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en).

For a personal account created after 13 November 2023, Google requires at least
12 testers opted into a closed test continuously for the preceding 14 days
before applying for production access. Recruit roughly 15–20 as a buffer; each
must use the opt-in link with the eligible account. Keep actual feedback and
fixes. That specific new-account requirement does not apply merely because a
new app is created on a restored pre-cutoff account, but restoration, all other
policy requirements and app review still apply. Confirm the selected account's
actual Console requirements; neither route guarantees immediate publication.
[Official testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en).

The release helper now separates four modes:

| Mode | Purpose |
| --- | --- |
| `preview` | Core game testing; ads and purchases off |
| `ad-test` | Official test ad IDs, child treatment and consent/lifecycle checks; purchases off |
| `billing-test` | Actual store product and deployed verifier; ad requests off |
| `production` | Validated real configuration after commercial acceptance |

Each mode writes its own directory under `build/releases/`. The preview cannot
test purchases. Billing tests need the real HTTPS endpoint in an ignored local
configuration and the backend's explicit test-purchase setting. Follow the
[purchase acceptance runbook](../../../services/purchase_verifier/ACCEPTANCE.md)
for setup, test payments, refund/restore cases and acknowledgement timing.

## Upload and commercial setup

1. Finalize the publishing account and package first. Continue the existing draft,
   or create the separately identified app after the older account is restored.
   Upload the matching signed AAB to the chosen test track with Play App Signing
   enabled and the private local upload key. Do not upload the current package
   to a replacement-package listing.
2. Create the non-consumable one-time product **`pocket_mayhem_remove_ads`**.
   Working price proposal: ₹149 in India / US$2.99, with regional prices configured
   in Play. The actual price button reads the localized store product.
3. Follow the [purchase-verifier deployment runbook](../../../services/purchase_verifier/README.md).
   This requires Firebase billing for Functions/Firestore, the Play app/product,
   a dedicated least-privilege service account authorized in Play, and the
   notification topic. No service-account key belongs in the app or repository.
4. Put the deployed HTTPS endpoint in ignored `config/production.json`, keeping
   exactly the same product and package IDs. Publish the saved AdMob consent
   message and test consent, restoration, refunds and purchase failures with
   licensed test accounts. Use official test ads during development.
5. Link the published store listing in AdMob and set the **app listing's public
   developer website** to https://mellowtock.web.app. The privately verified
   account website alone is not the store listing's developer website. The
   authorized seller declaration is already at `/app-ads.txt`.
6. Build with `bash tools/build_release.sh production config/production.json`
   and perform the [commercial acceptance matrix](MONETIZATION_AND_RELEASE.md).
   Production enablement remains off until those real-service tests pass.
7. Complete whatever testing/access steps the selected account requires, then
   submit for review. If using the new personal account, complete the closed-test
   requirement before applying for production access. A locally tested build or
   restored older account does not itself mean the app passed store review.

## Private signing backup

The upload key and password are under `~/.mellowtock/signing/`, outside Git.
`android/key.properties` is ignored and contains local signing configuration.
Back up that private directory securely before relying on it for releases.
Never send its contents in chat, upload it to the public repo, or regenerate it
for every build. The build number must increase on future Play uploads.

## Declarations and remaining verification

Answer the actual Play forms from the final build and SDK configuration. The
commercial build contains ads; the preview does not request them. The owner has
confirmed that **children and families are included**. Select the actual intended
age groups and complete the relevant Families declarations and SDK review. Do
not select an age category merely to avoid a requirement.

There are no banners. The optional age-band choice stays on the device and asks
for no birthday; it never relaxes universal child-directed ad treatment or the
G content-rating setting. Unknown age does not enable ad requests. Purchase
entry includes a grown-up check, and ads remain confined to eligible campaign
transitions. The local age selection and arithmetic gate are not identity checks
or verifiable parental consent, and do not replace any Play/AdMob obligations.

No account, user-generated content, social chat, location permission, contact
access or notification permission is part of the game. Local progress and drafts
are not uploaded. Android backup is disabled. The verification service processes
purchase tokens and short-lived anti-abuse IP hashes, while AdMob/UMP and Play
have their own data handling. Therefore do not mark the commercial build as
collecting no data. Review [Google Mobile Ads disclosure guidance](https://developers.google.com/admob/android/privacy/play-data-disclosure)
and the backend's privacy section before completing Data safety; update the
published policy to the exact deployed providers and retention settings.

Physical-device feel/performance, real Play billing/refunds, real UMP/ad rendering,
store content rating and review are release acceptance tasks. iOS uses the same
Dart game but needs its own native build, AdMob IDs, store product, Apple purchase
verification and release validation before sale.
