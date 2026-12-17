# Pocket Mayhem payment deployment

**17 December update.** The public ad-free app is live. Use the signed combined 1.1.0 (7) AAB for new internal tests, following the [current owner checklist](../../games/pocket_mayhem/docs/NEXT_RELEASE.md). The Firestore purchase ledger returned an aggregate count of zero on 17 December. Checkout, acknowledgement, restore and revocation are still pending. The 14 December details below describe the deployment and the historical billing-only candidate.

Verified on **14 December 2026**. The backend is running in **license-test
mode** for Pocket Mayhem Android. The restored Play Console shows the service
account as Active, and the owner confirmed both app permissions are saved.
At 20:04 IST, Google Play accepted both the product-catalog read and the
order-access check from the verifier's runtime identity. The next step is a
Play-delivered license-test purchase, acknowledgement, restore and refund.

## Resources and access

| Resource | Verified configuration |
| --- | --- |
| Project | `mellowtock`, number `606932787459`. Billing enabled. |
| Play app and product | `com.mellowtock.games.pocketmayhem`, one-time `pocket_mayhem_remove_ads`. The catalog API reports `buy` active in 174 countries/regions, backward compatible, single quantity. Configured prices include ₹150 in India and US$1.59 in the US. The Console's 13+ product label applies in the specified US states. |
| Runtime | Three second-generation Node 22 functions in `asia-south1`: `verifyPurchase`, `playPurchaseNotification`, `reconcilePurchases`. Each has zero minimum instances and a maximum of one. |
| Identity | `purchase-verifier@mellowtock.iam.gserviceaccount.com`. Keyless Google credentials, conditional Firestore data access on the default database, access to the verifier salt secret, and service-specific invoker access for the managed event and scheduler deliveries. |
| Verification URL in Android | `https://asia-south1-mellowtock.cloudfunctions.net/verifyPurchase`. The returned Cloud Run service URI is `https://verifypurchase-ugocwu6jiq-el.a.run.app`. Both were checked over HTTPS. |
| Play access check | Unscheduled private Cloud Run job `purchase-verifier-play-access-check` in Mumbai. Uses the same service identity. Only reads product configuration and order-page metadata. |
| Database | Owner selected Mumbai. Standard Firestore Native `(default)` in `asia-south1`. Rules deny client access. Raw token indexing is disabled. Google reports active TTL policies on `purchaseLedger.expiresAt` and `verifierRateLimits.expiresAt`. |
| Play notifications | `projects/mellowtock/topics/pocket-mayhem-play-purchases`. Google Play's notification publisher has publisher access on this topic. Eventarc delivers to the private regional receiver. |
| Reconciliation | Cloud Scheduler runs `firebase-schedule-reconcilePurchases-asia-south1` every 15 minutes using the service identity. |
| Configuration | `PURCHASE_SERVICE_ENABLED=true`, `PURCHASE_ALLOW_TEST=true`, `PURCHASE_REQUIRE_APP_CHECK=false`. The rate-limit secret is in Secret Manager in Mumbai. No Google service-account key is used. |

## Checks completed

- Deployed in disabled mode first. GET returned 405 and empty JSON POST returned
  503. After switching to license-test mode those checks returned 405 and 400.
  All responses passed the cache-control check. These probes send no receipt.
- The receiver logged the cloud smoke message at 19:49:30 IST and a second
  `play_test_notification_received` at 19:53:22 IST when the owner sent the
  Play Console test. This confirms delivery from Play. The scheduled job logged
  `reconciliation_complete` with an empty ledger and zero failures.
- Both protected collections returned 403 on unauthenticated reads. The runtime
  identity read the catalog and its prices. The app-scoped voided-order query
  requesting only page metadata returned 401 at 20:01:53 IST and HTTP 200 at
  20:04:07 IST. The successful job execution was
  `purchase-verifier-play-access-check-k4dn9`.
- The receipt endpoint (`purchases.productsv2.getproductpurchasev2`) initially
  returned `401 permissionDenied` at 20:05 IST. At **20:07:47 IST** Play
  rejected the same deliberately nonexistent token with **400 invalid**.
  With the same credentials in that execution (`purchase-verifier-play-access-check-d9r8h`),
  both the catalog and order metadata returned **200**. The diagnostic contacted
  Play directly and made no ledger entry. Verification and acknowledgement of
  a Play-issued token still require an adult license-test purchase.
  [Google's purchase lookup reference](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.productsv2/getproductpurchasev2)
- 32 backend tests, four Firestore emulator tests and 69 Flutter monetization
  tests passed. The [Android release record](../../games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md)
  identifies the signed billing bundle, its SHA-256 and native checks.
- The public [privacy notice](https://mellowtock.web.app/privacy#purchase-verification)
  and [terms](https://mellowtock.web.app/terms) cover the internal purchase
  flow. All six public pages and the seller file matched the Hosting build.

## Continue in the restored Play account

1. **App permissions are complete.** The owner confirmed **View financial
   data** and **Manage orders and subscriptions** under **App permissions →
   Pocket Mayhem**. The private job verified read access after the grant.
   [Play permission definitions](https://support.google.com/googleplay/android-developer/answer/10019561?hl=en)
2. The owner already sent the Play Console test and the function received it.
   The app's **Monetize with Play → Monetization setup** should retain the full
   topic and the option covering one-time products. The test message verifies
   delivery. A test purchase and refund will verify the actual order events.
   [Google Play notification setup](https://developer.android.com/google/play/billing/getting-ready)
3. Choose an adult tester. The restored account's publisher Google account
   already qualifies as a license tester. For a different account, open
   **Manage account → Play apps settings → Monetization settings → License testing**,
   select its email list and save. Add the chosen account to Pocket Mayhem's
   **Test and release → Testing → Internal testing → Testers** and save.
   For the current combined update, upload `build/releases/production/pocket-mayhem-production.aab` on the internal track after checking that code 7 is free. Use the internally tested binary for production. The earlier billing-only +6 remains a diagnostic artifact.
   [Play license tester setup](https://support.google.com/googleplay/android-developer/answer/6062777)
4. On a Play-enabled Android device, have that tester opt in, install from
   the internal link and open the game's settings. Confirm the price shown by
   Play. In **Settings → Remove ads**, complete the grown-up prompt and choose
   the Play test payment method labelled **always approves**. Confirm Play
   acknowledgement and the game's **Your workshop is ad-free** message. Reinstall
   with the same account and select **Restore purchases**. Then refund and
   revoke the test order in Play and check that the entitlement clears.
   Record only outcomes. Follow the [acceptance matrix](ACCEPTANCE.md)
   for pending, cancellation and recovery cases. [Google Play license testing](https://developer.android.com/google/play/billing/test)

License-test mode allows Google test purchases. An ordinary Play payment method
can still charge. Public sales, production ads and a public store rollout each
require a separate release decision.

## Reproduce and operate

The verifier's [.env.example](.env.example) lists its four nonsecret parameters.
Use the recorded values in the ignored `.env.mellowtock` and the project-scoped
deployment identity. From this service directory:

```sh
node tools/check_deploy_config.mjs --project mellowtock --mode license-test
node tools/probe_endpoint.mjs https://asia-south1-mellowtock.cloudfunctions.net/verifyPurchase enabled
```

For a replacement billing-test build, copy the game's
[`android.billing-test.example.json`](../../games/pocket_mayhem/config/android.billing-test.example.json)
to `config/android.billing-test.json`, set `PURCHASE_VERIFICATION_URL` to
the verified URL above, and run `bash tools/build_release.sh billing-test`
from the game directory. The artifact path is local and ignored. The
[signing handoff](../../docs/PROJECT_HANDOFF.md#recover-android-upload-signing)
identifies each game's established upload certificate and private recovery files.

### Recheck the Play grant

Run the existing job from a project-authorized Google Cloud CLI. On the
development Mac, run `export CLOUDSDK_CONFIG="$HOME/.mellowtock/cloud"` in
the working shell first. Each invocation performs two read requests.

```sh
gcloud run jobs execute purchase-verifier-play-access-check --project=mellowtock --region=asia-south1 --wait
gcloud logging read 'resource.type="cloud_run_job" AND resource.labels.job_name="purchase-verifier-play-access-check" AND jsonPayload.event="play_billing_access"' --project=mellowtock --limit=1 --format='table(timestamp,jsonPayload.catalogHttp,jsonPayload.productReady,jsonPayload.availableRegions,jsonPayload.orderReadHttp)'
```

The [probe](tools/probe_play_access.mjs) checks its attached identity, reads the
one-time product and requests only `pageInfo` from the voided-purchases API.
A healthy read check returns HTTP 200 for both calls and exits successfully.
For a persistent 401, provide Play support the package name, service-account
email and timestamp of the failure. Logs contain only status and configuration
counts. [Voided Purchases API](https://developers.google.com/android-publisher/voided-purchases)

The job runs the public probe source on a pinned Node 22 image. When the probe
changes, refresh its arguments from this directory. A Functions deployment
updates the three functions independently of this job.

```sh
probe_source=$(cat tools/probe_play_access.mjs)
gcloud run jobs update purchase-verifier-play-access-check --project=mellowtock --region=asia-south1 \
  --command=node --args="^@#@^--input-type=module@#@--eval@#@${probe_source}"
```
