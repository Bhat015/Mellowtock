# Pocket Mayhem payment deployment

Verified on **14 December 2026**. The backend is running in **license-test
mode** for Pocket Mayhem Android. The Play product exists. A request made as
the deployed service identity acquired the correct Android Publisher OAuth
scope. Google Play returned a purchase-read permission error. The owner
confirmed the restored Play account still needs the app-specific grant below.
No customer purchase, charge, acknowledgement, restore or refund was exercised.

## Resources and access

| Resource | Verified configuration |
| --- | --- |
| Project | `mellowtock`, number `606932787459`. Billing enabled. |
| Play app and product | `com.mellowtock.games.pocketmayhem`, one-time `pocket_mayhem_remove_ads`. Owner's Console shows option `buy` active, backward compatible and available in 174 countries/regions. Its 13+ product label applies in the specified US states. Prices were not visible in the screenshot. |
| Runtime | Three second-generation Node 22 functions in `asia-south1`: `verifyPurchase`, `playPurchaseNotification`, `reconcilePurchases`. Each has zero minimum instances and a maximum of one. |
| Identity | `purchase-verifier@mellowtock.iam.gserviceaccount.com`. Keyless Google credentials, conditional Firestore data access on the default database, access to the verifier salt secret, and service-specific invoker access for the managed event and scheduler deliveries. |
| Verification URL in Android | `https://asia-south1-mellowtock.cloudfunctions.net/verifyPurchase`. The returned Cloud Run service URI is `https://verifypurchase-ugocwu6jiq-el.a.run.app`. Both were checked over HTTPS. |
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
- Both protected collections returned 403 on unauthenticated reads. No real
  customer data was needed. The temporary read-only Play access diagnostic
  was removed after checking the application's permissions.
- 32 backend tests, four Firestore emulator tests and 69 Flutter monetization
  tests passed. The [Android release record](../../games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md)
  identifies the signed billing bundle, its SHA-256 and native checks.
- The public [privacy notice](https://mellowtock.web.app/privacy#purchase-verification)
  and [terms](https://mellowtock.web.app/terms) cover the internal purchase
  flow. All six public pages and the seller file matched the Hosting build.

## Continue in the restored Play account

1. As the owner, open **Users and permissions → Invite new users**. Enter
   `purchase-verifier@mellowtock.iam.gserviceaccount.com`. Under **App permissions**,
   select only Pocket Mayhem and grant **View financial data** and **Manage
   orders and subscriptions**. If already invited, check the package and both
   grants. The Cloud diagnostic observed HTTP 403 on the catalog and HTTP 401
   with a permission error on a read using nonexistent purchase evidence. Retry
   after Play applies the grant. [Google Play API setup](https://developers.google.com/android-publisher/getting_started)
2. The owner already sent the Play Console test and the function received it.
   The app's **Monetize with Play → Monetization setup** should retain the full
   topic and the option covering one-time products. The test message verifies
   delivery. A test purchase and refund will verify the actual order events.
   [Google Play notification setup](https://developer.android.com/google/play/billing/getting-ready)
3. Put an adult-controlled Google account on both the account's **License testing**
   list and the app's **Internal testing** list. Use **Test and release → Testing
   → Internal testing → Create new release**. Upload `build/releases/billing-test/pocket-mayhem-billing-test.aab`
   from the game directory, confirm **1.1.0 (6)**, and roll it out on the internal
   track. If Play has already used code 6 for a different bundle, build a new
   candidate with a higher code. The submitted ad-free 1.0.0+5 is a separate build.
4. On a Play-enabled Android device, have that tester opt in, install from
   the internal link and open the game's settings. Confirm the price shown by
   Play and use a clearly labelled **test** payment method. Verify the successful
   purchase and acknowledgement, restoration after reinstall, and revocation
   after refund. Record only outcomes. Follow the [acceptance matrix](ACCEPTANCE.md)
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
