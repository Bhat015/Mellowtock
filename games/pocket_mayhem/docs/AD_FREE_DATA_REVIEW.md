# Ad-free Android data review

## Conclusion and scope

For the reviewed **1.0.0+5** ad-free configuration of
`com.mellowtock.games.pocketmayhem`, the supported Play Data safety answer is
**No** to collecting or sharing the required user-data types. This conclusion
comes from the app's call paths, installed plugin source and native startup
components, including inspection of the installed Ads SDK provider bytecode.
It does not assume an SDK is inactive simply because no ad is visible.

This is a review of the first ad-free release only. Advertising, consent
requests, billing calls and purchase verification are disabled. Saved gameplay
and preferences stay on the device. There is no app analytics, remote crash
reporting, player account, cloud save or gameplay server.

The completed signed **ad-free +5** artifacts are identified by the canonical
[release-acceptance hash record](RELEASE_ACCEPTANCE.md), corresponding to local
`build/releases/ad-free/manifest.json`. Their SHA-256 hashes were independently
recomputed and matched that record. The later production-review screenshot does
not expand this technical audit's scope or establish Google's approval of its
Data safety conclusions.

The configuration file matches the recorded SHA-256
`9f70a732802bfb87dfa7c5e7a6c1fd750490fabfef71954a472dd9427a821e88`.
Both the merged manifest and the **packaged APK manifest**, read with
`apkanalyzer manifest print`, identify the new package, versionCode 5,
`allowBackup=false`, the two providers below and no advertising-ID/Ad Services
permissions. Prior +4 artifacts were not used for this conclusion. Native
device acceptance is recorded separately in [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md).
This review did not capture network traffic or claim to have observed zero packets.

Google defines collection in terms of data leaving the device, including SDK
transmissions. Local-only processing is excluded. An app that collects no data
still supplies a privacy policy and completes the applicable Data safety form.
[Play's Data safety definitions](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)

## Reviewed settings and app paths

The first-release configuration is [android.pending.json](../config/android.pending.json):

| Setting | Reviewed value / consequence |
| --- | --- |
| `ENABLE_TEST_ADS` | `false` |
| `ENABLE_PRODUCTION_ADS` | `false` |
| `PURCHASE_VERIFICATION_URL` | Absent; `verifierUri` is null and `billingConfigured` is false |
| `REMOVE_ADS_PRODUCT_ID` | Present for future use; a product ID alone does not enable billing |
| `AD_AUDIENCE` | `children_and_families`; inactive ads do not receive a request |
| AdMob identifiers | Present as configuration; neither ID triggers a request by itself |
| Android backup | `android:allowBackup="false"` in the merged manifest |
| Advertising permissions | `AD_ID` and all three Android Ad Services permissions absent |

The merged manifest still contains `INTERNET`, `ACCESS_NETWORK_STATE` and
`BILLING` permissions supplied by the app/dependencies. Their presence is not
evidence that data is transmitted; the relevant startup and call paths were
reviewed separately.

| Path | Result in this configuration |
| --- | --- |
| [main.dart](../lib/main.dart) | Loads bundled font licences, local preferences and the game; starts the monetization controller without blocking gameplay. |
| [MonetizationConfig](../lib/services/monetization/monetization_config.dart) | Both ad modes are disabled; missing verifier URL disables purchases. |
| [MonetizationController](../lib/services/monetization/monetization_controller.dart) | `_initializePlatformServices` skips the store stream, connection, product query, restore and verifier construction. `_refreshConsent` returns before any UMP request because ads are disabled. `_ensureAdsReady` and ad loading are also gated. Resume does not bypass these guards. |
| Purchase transport | `HttpPurchaseVerifier` is not constructed or called. No purchase receipt/token is sent to a backend. |
| [GameStore](../lib/services/game_store.dart) and progress | SharedPreferences only: puzzle progress, arrangements, goals, daily history, cosmetics and settings. No upload or cloud synchronization path. |
| [SoundService](../lib/services/sound_service.dart) | Plays bundled `AssetSource` files. No remote audio URL. Images and fonts are bundled too. |
| [HomeScreen](../lib/ui/home_screen.dart) | First-release UI hides ad/purchase/age-choice controls. Studio, privacy, terms and support actions pass fixed public URLs to `LaunchMode.externalApplication`; no save, age, device ID, receipt or player payload is appended. |

Old preferences left by a development build may contain a local age band or
cached evidence. The disabled billing/ads paths do not transmit those values.
The release audit should use a fresh ad-free installation, not a developer
installation containing work previously scheduled by an ad-test build.

## Native SDK and automatic-startup review

Resolved monetization components inspected:

| Component | Version |
| --- | --- |
| Flutter `google_mobile_ads` | 9.2.0 |
| Android `play-services-ads` / ads API | 25.5.0, standard SDK path; next-generation SDK not selected |
| Android User Messaging Platform | 4.0.0 |
| Flutter `in_app_purchase` | 3.3.1 |
| Android Flutter billing adapter | 0.5.0 |
| Android Play Billing Library | 8.0.0 |

The exact +5 merged manifest has two content providers:

- `com.google.android.gms.ads.MobileAdsInitProvider`. Inspection of the installed
  25.5.0 classes with `javap -c -p` shows `attachInfo` delegates to
  `com.google.android.gms.ads.internal.client.zzev`. That code reads application
  metadata, validates the AdMob application ID, logs configuration and calls
  the superclass. Both provider `onCreate` implementations return false. There
  is no ads initialization, measurement initialization or network call in this
  startup path. This finding is specific to the inspected version.
- `androidx.startup.InitializationProvider`. Its initializers are WorkManager,
  ProcessLifecycle and ProfileInstaller. These initialize local scheduling,
  lifecycle and runtime-profile infrastructure. The ad-free app enqueues no
  network work. Other declared ad/DataTransport services and receivers do not
  create an ad request merely by being listed in the manifest.

The generated Flutter registrant still registers the native plugins. The
Google Mobile Ads plugin constructor and `onAttachedToEngine` create codecs,
method channels, view factories, lifecycle wrappers and a preloader wrapper;
they do not call `MobileAds.initialize`, load an ad or start preloading. The
UMP wrapper creates `ConsentInformation` lazily when its methods are called,
which the disabled Dart path never does. The Billing plugin registers handlers;
its constructor does not construct/connect a `BillingClient` or query purchases.

Remaining registrations are local audio, preferences, JNI bridges, URL launching
and the transitive WebView plugin. WebView registration creates its handler/
factory infrastructure; the game creates no `WebViewController`, `WebViewWidget`
or embedded browser. No Firebase initialization provider, Firebase Analytics,
Crashlytics, Sentry or other app telemetry integration is present.

The manifest retains `DELAY_APP_MEASUREMENT_INIT`, but this review **does not
treat that flag as a privacy kill switch**. The provider and disabled call paths
above are the actual evidence. No native change is necessary for this reviewed
ad-free behavior.

Google's disclosure page describes the data the active Ads SDK collects and
shares, including IP addresses, interactions, diagnostics and identifiers. It
is relevant before enabling ads; it is not a reason to invent collection in
this configuration. Google also instructs developers to initialize the SDK
explicitly before ad loading, and notes initialization can preload ads.
[Ads SDK disclosure](https://developers.google.com/admob/android/privacy/play-data-disclosure),
[SDK initialization](https://developers.google.com/admob/android/quick-start)

## Website, support and form answers

Opening the studio/support/policy links launches the user's separate browser;
the app does not embed the site, send a player profile, or process the browser's
requests. Website requests independently reach Firebase Hosting, which handles
connection information including IP addresses. A person may also voluntarily
send an email to support, providing the information they choose to include.
The website privacy policy must continue to describe those website/email
practices. They should not be described as in-app analytics or a game backend.
[Firebase privacy information](https://firebase.google.com/support/privacy)

Use these answers for the reviewed ad-free release:

| Play item | Recommended answer / action |
| --- | --- |
| Collects or shares required user-data types | **No**, for the reviewed inactive SDK configuration and local-only game behavior. |
| Contains ads | **No**; no test or production ads are requested or shown. |
| In-app purchase availability | Disabled; do not advertise Remove Ads or require a billing product for this release. |
| User accounts | No app account creation or sign-in. Do not invent an account-deletion workflow. |
| Privacy policy | Provide the public policy URL, with app-local behavior distinguished from website Hosting and voluntary support email. |
| Audience | Declare the actual children/families age groups; ad-free status does not change the intended audience. |

No independent security certification or third-party audit is claimed. Do not
reuse these answers after enabling UMP, ads, purchases, analytics or any other
network feature. Data safety must cover the relevant versions distributed on
Google Play; do not upload a monetized/test-ad variant as though it were this
ad-free artifact.
[Play disclosure scope and form](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)

## Final artifact corroboration

The final +5 package, version, configuration hash, artifact hashes and packaged
manifest were matched as recorded above. A fresh-install runtime check can
corroborate this source audit by observing the app UID's network activity during
launch, play, music, settings, background/resume and relaunch. Observe external
browser traffic separately when deliberately opening support/policy links.

Runtime network capture was **not performed in this read-only review**. A
short no-traffic observation would support, but not replace, the startup/code
audit. Record any later runtime result against the exact installed artifact;
do not substitute the old ad-test probe or prior-version smoke evidence.
