# Pocket Mayhem — next monetized update

Preparation record: **11 December 2026**. The owner requested work on the next
ads/purchase update and is arranging Blaze billing. This guide covers local
preparation and the remaining deployment/store work; it does not certify live
advertising, purchases, Google approval or compliance.

## Preserve the submitted release

| Build | State and purpose |
| --- | --- |
| **1.0.0+5, ad-free** | Submitted on the restored older Play account. The owner's 10 December screenshot showed Production **In review**. Approval/public availability are not confirmed by that evidence. Preserve its signed files and manifest under `build/releases/ad-free/`. |
| **1.1.0+6, current local source** | Preparation for the next update: store connection timeouts/recovery, immediate ad suppression during ownership rechecks, and a combined sample-ad/purchase acceptance mode. This source version is not a submitted monetized release. |

Keep package **`com.mellowtock.games.pocketmayhem`**, the established private
upload key, and save/level compatibility. Use the existing Play app. Do not
recreate it, transfer the other draft, or modify the owner's unrelated apps.
Every distinct bundle uploaded to Play needs an unused version code: once code
6 is uploaded, a different test/production bundle needs code 7 or higher. A local
rebuild does not preserve artifact hashes. Follow the existing signing helpers;
do not generate a replacement key on a new machine.

The canonical submitted-artifact hashes and later native evidence belong in
[RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md). Its +5 ad-free results and earlier
SDK sample results do not establish acceptance of the new monetized build.

## Local implementation and limits

The game remains playable offline, with free hints/retries and no paid levels,
energy, account or cloud-save requirement. The later update offers one permanent
Remove Ads purchase, **`pocket_mayhem_remove_ads`**. The owner confirmed on 11 December that this product is **not created yet**.
The price is an owner/store decision; numbers in test fixtures are not configured prices.

Preserve these existing constraints:

- No banners. Interstitials can appear only on explicit **Next** after a new
  campaign completion: first ten wins and ten active minutes protected, then
  at least four new wins/five active minutes between ads, maximum two per session
  and four in a rolling 24 hours. Failure, retry, replay, daily play and final
  exits do not create an ad opportunity.
- Unknown/pending ownership suppresses ads and new purchases. Verification,
  acknowledgement, replacement-token handling and restoration must finish
  correctly; a local ownership flag or empty/missing callback is not proof.
- The intended audience remains **ages 6+ including children and families**.
  The neutral age choice stays local. Unknown age suppresses ads; all implemented
  bands use child-directed/G-rated ads and the separate UMP under-age flag.
  The grown-up purchase check does not verify identity or establish legal consent.
- Core play continues through store, consent and network failures. No bypass of
  the frequency, consent, ownership or family settings belongs in a store build.

The service preparation passed syntax checks, **31 unit/adapter/probe/preflight
tests and 4 Firestore emulator tests** under Node 22/JDK 17; the dependency audit
reported zero known vulnerabilities. The new local predeploy guard rejects
wrong-project/account choices, conflicting environment files and mismatched
test/live flags. An ignored disabled `.env.mellowtock` is prepared. These are
local results, not deployed-service or real-payment acceptance.

## Choose the correct build mode

Run build commands from `games/pocket_mayhem`. Examples containing a placeholder
verifier are intentionally rejected until configured. Configurations, outputs
and manifests are separate per mode under `build/releases/<mode>/`.

| Mode | Ads | Purchases | Configuration / use |
| --- | --- | --- | --- |
| `preview` / `ad-free` | Disabled | Disabled | `config/android.pending.json`. Preserve the submitted +5 ad-free directory; an unnecessary new ad-free build would overwrite its local paths. |
| `ad-test` | Google's official sample IDs | Disabled | `config/android.ad-test.json`. Native sample-ad/age/consent checks without a billing backend. |
| `billing-test` | Disabled | Real Play flow + deployed verifier | Copy `android.billing-test.example.json` to ignored `android.billing-test.json`; substitute the actual HTTPS URL. Use license testers. |
| `monetization-test` | Google's official sample IDs | Real Play flow + deployed verifier | Copy `android.monetization-test.example.json` to ignored `android.monetization-test.json`. Tests ads and Remove Ads together. Use license testers. |
| `production` | Publisher AdMob IDs | Real Play flow + deployed verifier | Ignored `config/production.json`, based on `production.example.json` and the approved public IDs in `android.pending.json`. Not the ad-free launch mode. |

```sh
bash tools/build_release.sh ad-test
# After the actual verifier/product and ignored configuration are ready:
bash tools/build_release.sh billing-test
bash tools/build_release.sh monetization-test
# Only after the production acceptance gates below:
bash tools/build_release.sh production
```

`monetization-test` combines sample ads with **real billing integration**; it
does not make payments free by itself. Google's license-test account setup is
what supplies test payment methods. Ordinary test-track users can be charged.
Confirm the account and test-payment notice in the purchase dialog before
proceeding. [Official billing testing guidance](https://developer.android.com/google/play/billing/test)

The client define is **`PURCHASE_VERIFICATION_URL`**, not
`PURCHASE_VERIFIER_URL`. Do not use a placeholder, credential-bearing URL,
redirect, service-account key or Firebase admin secret in a client build.
The verifier does not need a Firebase client configuration. The current client
does not send App Check tokens; keep server enforcement false until that feature
is deliberately implemented and tested.

## Actual cloud readiness

Read-only discovery on 11 December used the existing Firebase authentication
without switching global accounts. No APIs, IAM, resources or deployment changed.

| Resource | Observed result |
| --- | --- |
| Firebase/GCP project | `mellowtock`, number `606932787459`, **ACTIVE**. |
| Billing | Cloud Billing returned **`billingEnabled: false`**. Recheck after the owner completes Blaze. |
| Firestore / Functions | Metadata requests returned **`SERVICE_DISABLED`**. Database existence/location and function inventory could not be inspected; this does not prove an empty database. |
| Enabled services | Pub/Sub is enabled. The complete list lacked Android Publisher, Firestore, Cloud Functions, Cloud Run, Cloud Build, Artifact Registry, Cloud Scheduler, Eventarc and Secret Manager. |
| Intended runtime identity | `purchase-verifier@mellowtock.iam.gserviceaccount.com` returned **404**; not provisioned. |
| Intended RTDN topic | `projects/mellowtock/topics/pocket-mayhem-play-purchases` returned **404**; not provisioned. |
| Store integration | No deployed verifier URL, Play API grant or successful real purchase/refund/restore acceptance is established. |

This snapshot supersedes the earlier gcloud permission-denied discovery; it is
not a continuously refreshed status. Functions, Firestore, Scheduler, Pub/Sub,
Artifact Registry and secrets can incur charges. Instance/rate limits and budget
alerts do not impose a spending cap.

## Owner inputs and Console actions

1. **Finish Blaze for `mellowtock`.** Confirm its activation and select budget-alert
   recipients/thresholds. Confirm the default Firestore location before creation;
   proposed **`asia-south1` (Mumbai)** matches the service region. Inspect any
   existing database after the API becomes accessible. The database location
   cannot be changed after provisioning.
   [Firestore locations](https://firebase.google.com/docs/firestore/locations)
2. **Configure the existing Play app's permanent product.** Confirm the restored
   account's merchant/payments profile; AdMob payments are separate. In
   **Monetize with Play → Products → One-time products**, create
   `pocket_mayhem_remove_ads` with one **Buy** option (suggested option ID `buy`),
   preserve its backward-compatible setting, choose price/regions and activate
   it. No rental, preorder, multi-quantity or consumption. A draft option is not
   a working purchasable product.
   [Official one-time product setup](https://support.google.com/googleplay/android-developer/answer/16430488?hl=en)
3. **Grant app-scoped Play access after the runtime identity exists.** In the
   restored account's **Users and permissions**, invite the exact service-account
   email above for Pocket Mayhem only, with **View financial data** and
   **Manage orders and subscriptions**. Do not grant account-wide administration
   or unrelated apps. No JSON key is needed; the deployed service uses its
   runtime identity. [API setup](https://developers.google.com/android-publisher/getting_started),
   [Play permission scopes](https://support.google.com/googleplay/android-developer/answer/9844686?hl=en)
4. **Configure notifications and adult-controlled testers.** Once the managed
   topic/trigger are deployed, save the full RTDN topic in the app's Monetization
   setup, enable notifications for one-time products, and send its test message.
   Confirm trigger receipt, not just a Console publish-success message. Add the
   chosen accounts to both **license testing** and the selected test track; have
   them opt in and install through Play on a Play-enabled Android device. Keep
   addresses, receipts and order details private.
   [RTDN setup](https://developer.android.com/google/play/billing/getting-ready)
5. **Finish the existing AdMob app's readiness.** Link the actual public Play
   app when available, verify the developer-site/app-ads.txt discovery, and obtain
   app-readiness approval. The public listing's developer website should lead to
   `https://mellowtock.web.app`; private Play account website verification is a
   separate step. The hosted seller file alone is not approval. Review
   and publish the appropriate Privacy & messaging configuration; the recorded
   consent message is still a draft. Keep high-engagement ads off. Account/payment
   completion does not prove app readiness.
   [AdMob verification](https://support.google.com/admob/answer/14538460?hl=en),
   [UMP setup](https://developers.google.com/admob/flutter/privacy)

The agent can prepare and carry out the authorized API, service-account/IAM,
database, secret, topic and function setup after the dependent billing/location
decisions. The owner does not need to write backend code or send private keys.
Follow the [service deployment runbook](../../../services/purchase_verifier/README.md)
for exact commands and restricted IAM; never overwrite unrelated default-database
rules or deploy the studio Hosting site as part of a function deployment.

## Policy and Data safety work before distribution

The [ad-free audit](AD_FREE_DATA_REVIEW.md) applies only to inactive build 5.
Do not reuse its **No collection / No sharing** conclusion for active ads and
purchase verification. Complete a new evidence-based review for the resolved
SDKs and actual deployment. This section is a checklist, not prefilled answers.

| Area to inspect | Evidence needed for the new declaration/policy |
| --- | --- |
| Active Google Ads SDK | Reconfirm the packaged SDK/version and actual flags. Google's current 25.5.0 disclosure describes IP/general-location use, interactions, diagnostics and identifiers for advertising, analytics and fraud prevention. Record which apply under this app's configuration. Removing advertising-ID permission does not establish that all SDK data collection is absent. |
| Consent/age flow | Verify UMP requests, expected form/no-form behavior, privacy-options availability and error handling under the real publisher configuration. Do not change age treatment merely to force a test form. The local age band is not sent as a birthday/profile. |
| Purchase client and server | The client sends product, opaque purchase evidence and an optional purchase ID over HTTPS. The server retains purchase evidence/state for entitlement/acknowledgement/refund checks; it does not retain the optional client purchase ID. Review purchase-history/identifier categorization and provider request metadata from the actual deployment. |
| Storage/retention | Active purchase evidence is retained for restore/refund checks. Rejected/revoked raw tokens are cleared, terminal metadata has a 90-day TTL, never-granted records 30 days, rate records one day. TTL is asynchronous; verify cloud logs/backups separately. |
| Local gameplay and external links | Saves, cosmetics, audio and gameplay remain local. External browser/support-email processing remains separately described. Do not describe advertising SDK measurements as newly implemented gameplay analytics or invent accounts/cloud saves. |

The SDK disclosure is the starting point for its active behavior, not a substitute
for app-specific choices. [Google Mobile Ads data disclosure](https://developers.google.com/admob/android/privacy/play-data-disclosure)

Before distributing a network-enabled build:

- Map each actual data flow to its type, purpose, collection/sharing treatment,
  optionality and retention. Check service-provider exceptions individually;
  they do not automatically exempt an advertising SDK. Do not claim card-number
  collection if Play alone processes it and the app never accesses it, but review
  the purchase history/evidence the app does receive. Play's form covers the
  relevant distributed versions, regions and age groups, not only the new build.
  [Data safety definitions and payment guidance](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- Update the public policy at `https://mellowtock.web.app/privacy` with the new
  version's ads, verification providers, processing, retention and support/deletion
  process while retaining truthful build-5 distinctions. Review HTTPS transport,
  access restrictions and real operational deletion handling before checking
  those form answers. Do not claim an independent security review or a deletion
  capability that has not been established. Keep the public page accessible
  without login and linked from the app and listing.
  [Play review/privacy requirements](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)
- Update **Contains ads**, target-audience/family declarations, Data safety and
  relevant content-rating/purchase information for the intended distribution.
  Keep the real ages 6+ audience. Verify the resolved ad SDK is on the current
  Families self-certified list and that every added adapter is eligible; do not
  add mediation casually. Check actual ad formats/content/dismissal, child data
  restrictions and purchase presentation. Child tags or a grown-up arithmetic
  screen alone do not establish compliance. State the ads/purchase change clearly
  in release notes for existing users.
  [Google Play Families policies](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en)

Publish revised policies and complete the applicable declarations in coordination
with the first network-enabled test distribution. Do not label a sample-ad or
billing test bundle as the previously audited ad-free artifact. Test ads still
exercise network SDK behavior; a test payment still exercises purchase evidence.

## Ordered path to the update

1. **Finish local preparation.** Run current Flutter/analyzer/config checks and
   service tests. Build the official-sample `ad-test` artifact and record its
   native behavior separately. Keep production flags off and preserve +5.
2. **Confirm cloud readiness and deploy disabled.** After the required owner
   inputs and cloud authorization, enable prerequisites, provision the restricted
   identity/Firestore/secret/topic, and deploy the service with processing off.
   Run the offline preflight and token-free endpoint probe. The service requires
   command-scoped `PURCHASE_DEPLOY_MODE=disabled`; this is distinct from the
   client's build mode. Do not treat an HTTP probe as purchase acceptance.
3. **Configure Play/RTDN and enable controlled license tests.** Confirm product
   availability, app-scoped API access and managed notification receipt. Change
   server configuration to enabled/test allowed, then deploy with
   `PURCHASE_DEPLOY_MODE=license-test`. Finalize the policy/declaration work before
   distributing the corresponding test build.
4. **Accept billing alone, then ads and billing together.** Install the
   `billing-test`, then `monetization-test` artifact from the chosen Play track
   using license testers. Follow the full
   [purchase acceptance matrix](../../../services/purchase_verifier/ACCEPTANCE.md):
   approved/declined/pending, lost connection, timeout/reconnect, duplicate events,
   reinstall/restore, replacement purchase, acknowledgement recovery and refund/
   revocation. Confirm unknown ownership and verified Remove Ads suppress all
   sample ads. Record exact artifact, device, results and elapsed acknowledgement
   time without private evidence.
5. **Verify publisher-specific ads and production settings.** Sample ads cannot
   prove AdMob readiness or the publisher's privacy-message setup. After those
   external gates pass, validate the real configuration on registered test
   devices using the official testing workflow; never click live ads to test.
   Keep family flags and frequency protection intact.
   [Official ad-testing guidance](https://developers.google.com/admob/flutter/test-ads)
6. **Complete real-payment acceptance and submit deliberately.** Switch the
   server to test purchases disabled with `PURCHASE_DEPLOY_MODE=production`.
   Build the production configuration with an unused version code, complete the
   deliberately authorized real payment/refund/restore check using a designated
   non-license-test account, and record final
   native/configuration/signature/16 KiB evidence. Review the exact AAB, listing,
   policy and declarations before submitting the update to Play. Do not promote
   a sample-ad/test-purchase build as production. A submission remains pending
   until Google's outcome and actual Play delivery are observed.

License-test purchases have a three-minute acknowledgement deadline; ordinary
purchases have three days. The 15-minute scheduled sweep cannot meet the test
window by itself. Recover promptly through the client/notifications and inspect
the actual order; an automatic refund is not a successful recovery test.
[Billing test timing](https://developer.android.com/google/play/billing/test),
[purchase lifecycle](https://developer.android.com/google/play/billing/lifecycle/one-time)

## Native evidence and release decision

The signed **1.1.0+6 ad-test** AAB/APK passed packaging checks and native gameplay
on API 36 with 16 KiB pages. Direct upgrade from +5 retained progress; the local
age choice survived restart. A separate debug diagnostic exercised real UMP and
official test-ad load/show/dismiss callbacks. Exact hashes, scopes and limitations
are recorded in [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md). This does not
complete publisher consent, natural gameplay ad-placement acceptance, Play
purchase, physical-device or review gates. No new store upload was performed.

During a service incident, stopping the verifier does not stop sales or Google's
acknowledgement clock. Follow the service incident runbook, preserve its durable
ledger and address affected orders. Offline devices are not promised instant
refund propagation. Keep the core game usable throughout.
