# Pocket Mayhem — Play Console handoff

Prepared 9 December 2026. This is the setup to perform **after development**, as
requested by the owner. Creating the listing, running a closed test and passing
Google review are separate from building the software.

## Permanent identity

| Field | Value |
| --- | --- |
| Developer display name | Mellowtock Games |
| App title | Pocket Mayhem |
| Package/application ID | `com.mellowtock.pocketmayhem` |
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

Use the current signed 1.0.0+2 AAB for the internal installation check. The
[testing submission pack](store/README.md#testing-submission-pack) contains copy,
release notes, an invitation template and an empty feedback log. Its listing
correctly says ads and sales are disabled. The commercial listing above is for
the later enabled build.

Before closed-track submission, confirm the actual target audience and complete
SDK/data-disclosure review. The packaged release still includes the native ads
SDK, its initialization provider and advertising permissions despite the Dart
feature flags being off. Do not equate these flags with proof of zero SDK data
transmission. Closed testing requires Data safety; an app exclusively on internal
testing is exempt. [Official Data safety scope](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en).

The first closed test should use one track with approximately 15–20 recruited
testers as an operational buffer. Google's actual minimum is 12 people opted
in continuously for the preceding 14 days when applying for production access.
Recruitment is not enrollment: each tester must use the opt-in link with their
eligible Google account. Keep actual feedback and fixes; the numeric threshold
is not automatic public-release approval. [Official testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en).

For later purchase testing, prepare a dedicated billing-enabled signed test
artifact with the real verifier endpoint and ad requests disabled or official
test ads only. The present preview cannot test purchases. The release helper
currently offers only preview and production modes; it needs a separate test
configuration/build path before this step. License-test tokens also require
the backend's explicit test acceptance setting.

## Upload and commercial setup

1. Create the game using the identity above. Upload the signed AAB to the chosen
   test track, with Play App Signing enabled and the private local upload key.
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
7. Complete the account's required closed-testing period and apply for production
   access. The user has accepted that this takes days; do not bypass the process
   or claim a locally tested build has passed store review.

## Private signing backup

The upload key and password are under `~/.mellowtock/signing/`, outside Git.
`android/key.properties` is ignored and contains local signing configuration.
Back up that private directory securely before relying on it for releases.
Never send its contents in chat, upload it to the public repo, or regenerate it
for every build. The build number must increase on future Play uploads.

## Declarations and remaining verification

Answer the actual Play forms from the final build and SDK configuration. The
commercial build contains ads; the preview does not request them. The intended
positioning is a general casual puzzle game, not a directed-to-children product;
confirm the actual target-age choices and creatives before submission. Do not
select an age category merely to avoid a requirement.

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
