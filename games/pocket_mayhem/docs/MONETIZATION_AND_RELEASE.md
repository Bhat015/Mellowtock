# Pocket Mayhem: monetization and release

The first public release is **ad-free with no in-app purchases**. The commercial
plan and integrations below apply to a later update. Firebase purchase deployment,
merchant setup and AdMob readiness are not prerequisites for the first release.
The confirmed intended audience is ages 6 and up.

Decision record and implementation contract. Researched December 8, 2026; implementation status reconciled December 10, 2026.

## Product promise

Pocket Mayhem is free to play. In the later monetized update, a single
non-consumable store purchase will remove automatic advertising. The first
release has no purchases or advertising. There are no subscriptions, purchased
lives, paid retry buttons or energy timers. A failed attempt can be retried
immediately. Core play and saved progress work without a backend connection.

The commercial build uses occasional interstitials between completed levels. No banners, rewarded ads, app-open ads, or advertising during a contraption simulation are included. The first release does not need Firebase for gameplay. A small secure purchase-verification service is a separate requirement for enabling sales in this implementation.

Pricing is a product decision still to configure in the stores. Start by evaluating a one-time price around US$2.99 with an India price around ₹149; these are proposed price points, not configured prices or revenue forecasts. Display the localized price returned by the store. Never hardcode a price in the purchase button.

## Exact advertising policy

An interstitial may appear only when the player deliberately presses **Next** after completing a previously uncompleted campaign level. The celebration is visible before the player presses Next. A retry, repeat completion, failure, app launch, app resume, exit, Back action, or menu visit never triggers an interstitial.

Every condition must be satisfied:

| Condition | Rule |
|---|---|
| New-player protection | No interstitial through the first 10 distinct level completions, and none before 10 minutes of accumulated active play. Earliest possible boundary is Next after the 11th distinct completed level. |
| Progress since the previous shown ad | At least 4 newly completed levels. Replaying an old level does not advance this counter. |
| Active time since the previous shown ad | At least 5 minutes. Both the win and time conditions apply. |
| Session cap | At most 2 shown interstitials. A session continues across quick restarts; 30 minutes without observed activity starts a new session. |
| Rolling cap | At most 4 shown interstitials in the preceding 24 hours, persisted locally. This is not a calendar-midnight reset. |
| Ownership | No verified remove-ads entitlement; no purchase, restoration, or unresolved verification in progress. |
| Privacy | UMP currently permits requesting ads. |
| Readiness | A preloaded, unexpired ad is already available. Never make Next wait for an ad download. |
| App state | App is foregrounded and no ad or other Next transition is already in progress. |

Active play means foreground time on the playable board, while placing objects or watching the player's attempt. The caller must stop reporting time on result screens, menus, pauses, or a fully idle board. The controller ignores suspended frames longer than two seconds and ignores background/ad time. This is an active-play budget, not elapsed time since installation.

The quota is consumed only after the SDK reports that the ad actually showed. A failed request, failed presentation, or skipped opportunity neither consumes quota nor forces an ad later. Eligibility is reconsidered at a future qualifying Next action. Reloading the app does not erase frequency history. Device-clock rollback retains future-dated entries conservatively. Local frequency records are not an anti-tamper system.

The final level returns to the workshop without invoking the ad hook. Do not add an ad between a win and its share/replay action. If no ad can be shown, continue immediately.

`GameScreen._next()` checks daily/final-campaign exits before invoking the ad
hook. Replays also consult saved campaign completion, so an older or recovered
ad-policy record cannot make an already-solved puzzle an ad opportunity.

This placement follows AdMob's guidance to use natural content breaks, avoid surprising users during a task, and preload rather than displaying an ad after the next screen has already appeared. Our numerical caps are product choices, not Google-mandated thresholds. [Interstitial policy](https://support.google.com/admob/answer/6201362?hl=en), [Flutter interstitial implementation](https://developers.google.com/admob/flutter/interstitial).

## Implemented service boundary

The app uses `MonetizationController` in `lib/services/monetization/monetization_controller.dart`. It owns a pure `AdPolicy`, consent/advertising lifecycle, store events, and a purchase verifier. Gameplay does not import an advertising SDK.

| Public API | Integration contract |
|---|---|
| `initialize()` | Call once. Reads local frequency data; store and consent work continues asynchronously so opening the game is not blocked on networking. |
| `trackActivePlay(Duration)` | Call with actual foreground playable-board time. Do not include menu, result, paused, or idle time. |
| `recordLevelCompletion(String)` | Call once per successful attempt. Returns whether this is the first completion of that stable level ID. |
| `beforeNextLevel(firstCompletion: ...)` | Await only from a win-screen Next action. Disable Next until it finishes. It returns immediately when no eligible ready ad exists. |
| `adsRemoved` | True only after the verifier accepts store purchase evidence in this running app session. |
| `purchaseAvailable`, `priceLabel` | Show a usable purchase button only when the product and store are available; render the store-localized price. |
| `buyRemoveAds()` | Starts the store's non-consumable purchase flow. A tap never grants ownership. |
| `restorePurchases()` | Requeries the same store and verifies restored evidence. Expose Restore purchases only in billing-configured builds. |
| `privacyOptionsRequired`, `showPrivacyOptions()` | Expose Privacy choices when required by UMP. |
| `statusMessage` | Concise purchase/restoration feedback; do not show it as a gameplay-blocking alert. |

No local boolean grants ownership. Pending payment is not ownership. Invalid or unavailable verification does not grant ownership and does not complete the transaction. While ownership is unresolved, interstitials are suppressed and gameplay remains available. In-memory verified ownership survives temporary network failures during that process; a fresh app process restores from the store and re-verifies cached store evidence. The evidence cache is not an entitlement.

Purchase restoration is for the same Google Play account on Android, including a reinstall or another Android device. StoreKit provides the corresponding Apple-account flow when iOS launches. A Google Play purchase does not automatically transfer to the App Store. Cross-store ownership and cloud game-progress synchronization are outside this release.

The controller subscribes to store events before querying products, serializes verification, grants a verified entitlement, and then calls `completePurchase` when needed. A failed completion can be retried by store redelivery/Restore. The server must independently acknowledge an accepted Android purchase so an app crash or lost connection does not strand it. Flutter's plugin requires completing transactions; on Android an unacknowledged purchase is refunded after three days. [Flutter purchase plugin](https://pub.dev/packages/in_app_purchase), [purchase lifecycle](https://developer.android.com/google/play/billing/lifecycle/one-time).

Restoration waits for both successful native method completion and an explicit restored-event batch, which can be empty. A missing or delayed batch never becomes evidence of non-ownership just because a timeout elapsed. A timeout leaves ownership unknown and ads suppressed. Duplicate restore requests share the current operation. Tests exercise a batch arriving after native completion and a batch that never arrives.

## Build modes and configuration

An ordinary build has **advertising and purchases disabled**. It has no fake price, fake buy success, or development entitlement toggle. The game is fully playable in that mode.

Owner-supplied Android AdMob IDs are recorded, with both ad flags disabled, in
[`config/android.pending.json`](../config/android.pending.json). The older Play
account is restored and selected for a fresh app; the newer account's draft
remains untouched. The owner chose an ad-free first release and ages 6 and up.
Ads, Remove Ads and the purchase backend are deferred to a later update. AdMob
payments are complete; remaining commercial setup does not block the ad-free
launch. See the [setup record](../config/README.md).
The signed preview and ad-free helpers read this file explicitly and keep both
ads and sales disabled.

To exercise the real advertising adapter in a development build, set `--dart-define=ENABLE_TEST_ADS=true`. The controller then uses Google's platform-specific interstitial test units:

| Platform | Interstitial test unit |
|---|---|
| Android | `ca-app-pub-3940256099942544/1033173712` |
| iOS | `ca-app-pub-3940256099942544/4411468910` |

The native app ID must also be configured. The Android sample app ID is `ca-app-pub-3940256099942544~3347511713`. IDs containing `~` identify the AdMob app; IDs containing `/` identify ad units. They are not interchangeable. Use only official test ads in development. [AdMob setup](https://developers.google.com/admob/flutter/quick-start), [test ads](https://developers.google.com/admob/flutter/test-ads).

Production advertising requires all of the following compile-time values:

| Dart define | Required value |
|---|---|
| `ENABLE_PRODUCTION_ADS` | `true` |
| `ENABLE_TEST_ADS` | `false` / omitted |
| `ADMOB_ANDROID_APP_ID` | Real Android AdMob app ID; must match native manifest configuration. |
| `ADMOB_ANDROID_INTERSTITIAL_ID` | Real Android interstitial ad unit ID. |
| `ADMOB_IOS_APP_ID` | Real iOS app ID when producing an iOS advertising build. |
| `ADMOB_IOS_INTERSTITIAL_ID` | Real iOS interstitial unit when producing an iOS advertising build. |
| `REMOVE_ADS_PRODUCT_ID` | Active non-consumable store product ID, identical to the verifier allowlist. |
| `PURCHASE_VERIFICATION_URL` | Deployed HTTPS verification endpoint. |

Purchases are unavailable without a product ID and an HTTPS verifier URL. Production ads also remain disabled until those purchase settings and real ad IDs are present. Google sample IDs are rejected for production advertising. This gives the production ad-supported build a functioning remove-ads path.

The Android Gradle configuration decodes `ADMOB_ANDROID_APP_ID` from Flutter Dart defines and supplies the `${admobAppId}` manifest placeholder. With no configured value it falls back to Google's test app ID for local development. The iOS plist currently contains Google's official sample app ID; it must be replaced/configured with the real iOS app ID before a production archive. The release guard checks the final native artifact against the same configuration JSON used by Flutter. App IDs are public identifiers, not secrets. Never put service-account credentials or store private keys in Dart defines or the application bundle.

Add Android metadata `com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT=true` to delay measurement initialization until the app deliberately initializes the SDK. Configure native IDs for each build mode. A plugin's native presence is not equivalent to a promise that no SDK data is collected; verify the final SDK behavior and declare actual collection in the store forms.

## Consent and privacy

Before enabling production ads, create the relevant privacy messages in AdMob and test them. Request updated UMP consent information on each app launch. Display required forms, then check `canRequestAds()` before requesting ads. Do not invent a consent boolean or infer consent from the user's location. Preserve the Privacy choices entry point when UMP requires it. A consent failure leaves the game usable and ads suppressed. [Official UMP workflow](https://developers.google.com/admob/flutter/privacy).

The adapter separates consent loading from presentation. Forms wait for a visible home surface; route transitions, background state and disposal prevent stale presentation. Privacy changes discard preloaded ads and invalidate in-flight loads. Native UMP settings and actual publisher configuration still require device acceptance.

The owner selected children and families on 10 December. A neutral local-only age-band choice precedes ad requests; missing or invalid choice blocks them. All bands use AgeRestrictedTreatment.child and MaxAdContentRating.g before SDK initialization, while UMP separately receives tagForUnderAgeOfConsent=true. No exact birthday is collected and no age band is sent to our backend. The Android manifest removes AD_ID and AdServices permissions; this is not a zero-data-collection claim. A local grown-up check precedes purchase/support actions and does not replace store authentication or legally required parental consent. Declare the actual intended store age groups and verify Families SDK/creative requirements before release. [AdMob age/consent guidance](https://developers.google.com/admob/flutter/privacy/gdpr).

Provide a public privacy-policy page and an in-app link, a support contact, accurate Google Play Data safety/Ads declarations, and disclosure of the advertising SDK's actual behavior. The offline core does not make the ad-supported release a no-data-collection app. No analytics or Firebase SDK is assumed in this plan.

## Secure verification service: release gate for sales

The HTTP client and Android verification backend are implemented. The service in [`services/purchase_verifier`](../../../services/purchase_verifier/README.md) passes 26 unit/adapter/probe tests and 4 Firestore emulator tests, including acknowledgement recovery through lookup outages/process restarts, refund ordering, and disabled-service notification retries. **It is not deployed or authorized in Play yet.** Leave sales disabled until deployment, store configuration and live acceptance tests are complete.

The implemented service uses Firebase Functions and a server-only Firestore purchase ledger. Its runbook covers the concrete deployment, service identity, permissions, notifications and cost controls. Core gameplay remains independent of this service. Deploying paid infrastructure and configuring access are separate from the completed local implementation.

Request contract sent by the app:

```json
{
  "schemaVersion": 1,
  "productId": "pocket_mayhem_remove_ads",
  "purchaseId": "store-provided identifier or null",
  "source": "google_play",
  "verificationData": "opaque store verification evidence"
}
```

Accepted response contract:

```json
{
  "status": "valid",
  "productId": "pocket_mayhem_remove_ads",
  "entitlement": "remove_ads"
}
```

`status` may also be `revoked`, `rejected`, or a retryable/unavailable value. The client grants only an explicit `valid` response for the exact configured product and `remove_ads` entitlement. HTTP errors, malformed JSON, mismatched product IDs, redirects, oversized responses, and timeouts grant nothing. The client uses HTTPS, a 12-second overall request limit, and a 64 KiB response limit. Do not log purchase evidence.

Server implementation responsibilities:

1. Authenticate to the Google Play Developer API using server-held credentials with the minimum required access. Allowlist our package name and remove-ads product; never trust a client-supplied package identity.
2. Verify the purchase token directly with Google and require the purchased state. Reject pending/canceled, wrong-package, wrong-product, or revoked purchases. Validate Apple evidence with the appropriate Apple server APIs when iOS is enabled.
3. Keep an idempotent purchase ledger keyed by token/transaction identity. A repeat restoration of a legitimate purchase must return the existing entitlement, not be rejected as fraud solely because the token was already seen.
4. Acknowledge a valid Android non-consumable reliably after durable entitlement delivery; retry transient errors. Never consume the remove-ads purchase. Store unfinished acknowledgement work so it survives a function restart.
5. Handle real-time developer notifications and reconcile refunded/revoked purchases with store APIs. Return explicit revocation only from authoritative store evidence. A network error is not revocation.
6. Apply rate limits, request-size limits, endpoint monitoring and redacted logs. Keep the service's store credentials in its secret manager. Evaluate Play Integrity/App Check if actual abuse warrants it; do not mistake a client API key for authentication.

Google recommends verifying purchases and handling sensitive billing logic on a secure backend. Its token-based APIs support server verification and acknowledgment. The ledger must support legitimate duplicate delivery and recovery, while refusing reuse for unrelated entitlements. [Billing security](https://developer.android.com/google/play/billing/security).

The client deliberately keeps no permanent trusted local entitlement. It retains the last accepted store evidence in application-private preferences so the server can re-check the original purchase even when it disappears from the store's owned-items query. An empty snapshot triggers re-verification of that evidence; only a server rejection/revocation clears the corresponding accepted ownership. An unavailable verifier leaves ownership unresolved and ads suppressed. A new app process never grants access from the cached receipt alone. Cached evidence is never completed as if it were a fresh native transaction.

This evidence contains a purchase token/receipt: do not log it, include it in support exports, or expose it in analytics. The current application-private preferences are not an encrypted vault; evaluate secure storage and platform backup exclusions before production according to the final privacy design. Device backup or modification does not make the receipt authoritative, because the server still validates it. Real-store refund and account-switch behavior still requires acceptance testing. Do not advertise cross-store transfer or permanent offline verification capabilities that this client does not implement.

## Verified dependency baseline

The machine currently has Flutter 3.41.4 / Dart 3.11.1, Android SDK and build tools 36, Java 17, and Xcode 27.2. The following package requirements were checked against package metadata; actual resolved versions belong in `pubspec.lock`.

| Package | Compatible baseline / notes |
|---|---|
| `google_mobile_ads` | 9.2.0 requires Dart >=3.10 and Flutter >=3.38.1. Its Android plugin uses minSdk 24, compileSdk 36, Mobile Ads 25.5.0 and UMP 4.0.0. |
| `in_app_purchase` | 3.3.1 requires Dart ^3.10 and Flutter >=3.38.0. |
| `in_app_purchase_android` | The compatible 0.5.0 release uses Play Billing 8.0.0. Newer 0.5.x releases require Dart 3.12 / Flutter 3.44, so do not force them onto this SDK. Let dependency resolution select a compatible version and inspect the lockfile. |
| `in_app_purchase_storekit` | 0.4.17 metadata accepts Dart ^3.11 and Flutter >=3.41.0; lock the resolved version before iOS release work. |

Sources: [Google ads package](https://pub.dev/packages/google_mobile_ads), [purchase package](https://pub.dev/packages/in_app_purchase), [Android purchase versions](https://pub.dev/packages/in_app_purchase_android/versions), [StoreKit package](https://pub.dev/packages/in_app_purchase_storekit).

Billing 7's new-app/update extension ended November 1, 2026. Billing 8 remains supported for submissions until August 31, 2027, with the documented extension process after that. Recheck before a later submission. [Billing version deadlines](https://developer.android.com/google/play/billing/deprecation-faq).

## Android release requirements and concrete checks

- Use application minSdk 24 to satisfy the current advertising plugin. Target Android 16/API 36; it is the requirement for new phone/tablet submissions from August 31, 2026. [Target API policy](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en).
- Produce a signed Android App Bundle with the intended permanent package ID and version. Back up the upload key securely; keep passwords and keys outside source control. Use Play App Signing. [Flutter release guide](https://docs.flutter.dev/deployment/android).
- Inspect the release bundle's actual dependency graph and merged manifest, including Billing version, advertising IDs, permissions and SDK initialization metadata. Source configuration alone is insufficient evidence of the packaged result.
- Verify 16 KiB native-library alignment and run on a 16 KiB Android environment. Flutter and third-party SDKs contain native code, so do not assume this is automatically handled by a Dart-only game. Validate both binary alignment and actual execution for every release before upload. [16 KiB guidance](https://developer.android.com/guide/practices/page-sizes).
- Run the game on a real Android phone; check slow/low-memory devices, background/resume, interrupted simulations, audio, haptics, offline launch, save recovery and readable touch targets. Use Play's pre-launch report on the candidate AAB.
- Complete actual audience/content-rating, Ads, Data safety, privacy policy, support contact, screenshots, icon, feature graphic and store-description entries. Declare only implemented and tested features.
- If using a personal Play account created after November 13, 2023, recruit at least 12 testers continuously opted in for 14 days, then apply for production access. The owner selected a personal account and has completed verification. Confirm the required testing track and production-access gate in that account’s Console; public launch remains distinct from generating or uploading a working build. [Testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en).
- Allow for Google review: it can take up to seven days and longer exceptionally. [Publishing review guidance](https://support.google.com/googleplay/android-developer/answer/9859751?hl=en).

## Monetization acceptance tests before enabling production

The repository tests cover policy thresholds/persistence, response validation, honest default-disabled behavior, delayed/missing restoration batches, duplicate restore calls, persisted-evidence recovery, explicit revocation after an empty snapshot, and withholding acknowledgment when verification is unavailable. They do not prove native ad rendering, store payments, live store verification or store compliance. Complete these device/store tests with official test ads and licensed/sandbox store accounts:

| Scenario | Required result |
|---|---|
| New player, 10 wins, many retries, less than 10 active minutes | No forced ads. |
| 11th new win after 10 active minutes, Next, ready test ad | One test interstitial at the transition; next level only after dismissal. |
| 4 wins in less than 5 active minutes, or 5 minutes with 3 wins | No second interstitial. |
| Session and rolling caps, restart, background, clock rollback | Caps hold; paused/background time does not earn ad eligibility. |
| No connection, no fill, consent denied/error, SDK load/show failure | Gameplay continues; no later surprise ad on a playable board. |
| Double tap Next, navigate away, dispose during SDK callback | One transition and at most one ad; no crash or stale overlay. |
| Purchase succeeds and verifier accepts | Ads stop; price comes from store; store transaction completes. |
| Payment pending, canceled, fails, wrong product, verifier timeout | No false entitlement or premature acknowledgement; useful feedback and continued play. |
| Kill app after payment, before verification/acknowledgment | Store redelivery/server processing recovers; no duplicate charge or permanent lost entitlement. |
| Reinstall or second Android device with same buying Play account | Restore verifies the non-consumable and removes ads. |
| Refund/revocation, including absent owned-item result | Server/client reconcile ownership without treating a temporary outage as a refund. |
| Change privacy choices after an ad was preloaded | Dispose stale ad; use current consent before any later request. |
| Paid player offline / server temporarily unavailable | Game remains playable; do not show forced ads while ownership is unresolved. |

## Owner-provided release inputs

Already confirmed: the older 2020/2021 Play account is restored and account
Policy status is clear. The new source package is `com.mellowtock.games.pocketmayhem`,
version `1.0.0+5`. The owner's 10 December 2026 screenshot shows Production
5 (1.0.0) **In review**, confirming accepted upload of this package. The newer
account's draft and older apps stay untouched. AdMob IDs/payments, disabled
high-engagement ads, a saved consent draft, family audience and live policy pages
are confirmed. Public approval, physical-phone/Play-installed acceptance and
internal-track execution are not yet evidenced; exact countries and submitted
declaration answers are not exposed by the screenshot. Follow the existing review
in [the current handoff](PLAY_CONSOLE_HANDOFF.md); do not repeat app creation or
upload code 5 again without need. A changed upload must use code 6 or higher.
Merchant/product configuration,
privacy messaging, Blaze/backend deployment, Play API permissions and actual
commerce acceptance are deferred to the monetized update.

No credentials should be pasted into source files. App and ad-unit IDs are safe configuration; service-account private keys and signing secrets are not. Account creation, identity checks, payment-profile setup and store review are external steps. Keep a working ad-free development build available while those steps proceed.

## Read-only release configuration gate

Copy `config/production.example.json` into the actual production configuration and replace every placeholder. This file contains public IDs and an endpoint, never signing passwords or server credentials. The example intentionally fails validation. Pass the same completed file to Flutter through `--dart-define-from-file` so the Dart runtime and native Android app-ID placeholder agree.

Run a source preflight:

```sh
python3 tools/check_release_config.py --config config/production.json --platform android --source-only
```

After building, validate the release merged manifest from that exact build, not a debug manifest or an older artifact. The path varies by Android Gradle Plugin version:

```sh
python3 tools/check_release_config.py --config config/production.json --platform android --native-artifact PATH_TO_RELEASE_MERGED_ANDROID_MANIFEST
```

For an iOS archive, include `IOS_BUNDLE_ID`, `ADMOB_IOS_APP_ID`, and `ADMOB_IOS_INTERSTITIAL_ID` in the configuration and pass the archived app's final `Info.plist` with `--platform ios`. The validator rejects Google test IDs, unresolved configuration placeholders, development verifier URLs, mismatched native application IDs, missing delayed-measurement metadata, debug signing selected in Gradle, and incorrect Android SDK levels in the merged artifact. It performs no uploads or network requests.

This gate verifies configuration, not the honesty or availability of an arbitrary server. An HTTPS endpoint still needs real store-backed verification. Signing-certificate inspection, backend tests, SDK device tests and native 16 KiB validation remain separate release checks.

## Acceptance build modes and current evidence

[Release acceptance](RELEASE_ACCEPTANCE.md) records the account/package decision,
family policy implementation, physical-device checks and test matrix. The release
helper supports `ad-free`, `preview`, `ad-test`, `billing-test` and `production`.
The submitted ad-free release disables ads and purchases; the helper's mode named
`production` is the future monetized configuration, not the Play production track.
Billing testing no longer requires enabling production ads. All build modes get
source and merged-manifest checks, including package and prohibited permissions.
Mode-labelled AAB/APK copies and hashes live in ignored `build/releases/<mode>/`.
A real configured endpoint and a licensed Play tester are still required for
billing-test; the build flag alone does not make purchases free.

The separate tools-only native ad probe uses official Google sample IDs and no
purchase flows. Native sample-ad/UMP callbacks do not prove the publisher's
message or production inventory is configured correctly. Store acknowledgement
acceptance and family creative/dismissal checks remain external release gates.
