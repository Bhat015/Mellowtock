# Pocket Mayhem purchase verification

Firebase Functions v2 service for the Android one-time **Remove Ads** purchase.
The first store release is intentionally ad-free, with purchases disabled.
**Cloud deployment and commerce setup are deferred to a later monetized update**;
this service is not required to release or play the initial game.

Implementation and local tests are present. **It has not been deployed, granted
Play API access, or tested against a real store purchase.** Sales must remain
disabled until those release checks pass. No cloud API or billed resource was
enabled while implementing this service.

The core game remains offline. This service has no player accounts, game saves,
advertising endpoint or Apple receipt support.

## Fixed identities and client contract

| Setting | Value |
| --- | --- |
| Google Cloud / Firebase project | `mellowtock` |
| Android package allowlist | `com.mellowtock.games.pocketmayhem` |
| Product allowlist | `pocket_mayhem_remove_ads` |
| Entitlement | `remove_ads` |
| Functions region | `asia-south1` |
| Runtime | Node.js 22 |
| Runtime identity to provision | `purchase-verifier@mellowtock.iam.gserviceaccount.com` |
| RTDN topic to provision | `projects/mellowtock/topics/pocket-mayhem-play-purchases` |

The owner has confirmed restoration of the older Play developer account and
chosen a fresh app there using this package, starting with client version
`1.0.0+5`. This is the local configuration, not a guarantee of package
availability: the first accepted Play upload must confirm it. The previous
draft on the new account is a separate app. Its events and purchase tokens are
not accepted as this app's entitlements. This service was never deployed for
the draft, so no production purchase-ledger migration is being performed.

The client posts JSON to the deployed `verifyPurchase` HTTPS URL. Copy the
actual URL reported by deployment into the game's `PURCHASE_VERIFICATION_URL`;
do not assume a local or example URL is a working verifier.
Set the game's `REMOVE_ADS_PRODUCT_ID` to `pocket_mayhem_remove_ads`. These are
public Flutter build defines, distinct from this service's deployment parameters.

```json
{
  "schemaVersion": 1,
  "productId": "pocket_mayhem_remove_ads",
  "purchaseId": null,
  "source": "google_play",
  "verificationData": "opaque Google Play purchase token"
}
```

The optional client `purchaseId` is not trusted, compared as proof, or stored.
The server fixes package/product identity independently of the request.
The response retains the existing Flutter contract:

```json
{
  "status": "valid",
  "productId": "pocket_mayhem_remove_ads",
  "entitlement": "remove_ads"
}
```

Other statuses are `pending`, `unavailable`, `rejected` and `revoked`.
Only `valid` grants ownership. Retryable responses may include
`retryAfterSeconds`; the current Flutter client treats unknown/pending statuses
as unavailable and can retry through restore or subsequent store events.
HTTP failures must also grant nothing. This service never returns receipt
contents, transaction IDs, Google error bodies or token hashes to the client.

## Verification and recovery

1. Validate method, JSON body, exact schema/product/source and bounded token.
   Query-string requests are rejected. The application body limit is 16 KiB;
   the managed platform may parse a request before the handler runs.
2. Apply atomic Firestore fixed-window caps: 120 requests per minute globally,
   20 per reported client IP, and 10 per purchase token. IPs are HMAC-hashed
   with a daily partition and a Secret Manager salt. Limits are a defense
   against accidental loops and basic abuse, not a guarantee against DDoS.
3. Acquire a 60-second per-token transaction lease. Concurrent requests return
   retryable status; a stale lease owner cannot overwrite a newer result.
4. Ask Google's `purchases.productsv2.getproductpurchasev2` API for the fixed
   package. Require the exact product, `PURCHASED`, one permanent item, one
   remaining refundable quantity, an unconsumed state and a recognized
   acknowledgement state. Missing/new fields fail closed. License-test
   purchases are rejected unless the explicit test configuration is enabled.
5. Persist entitlement delivery plus pending acknowledgement before calling
   `purchases.products.acknowledge`. Never consume this product. Return `valid`
   only when acknowledgement succeeded or Google confirms it already happened.
   A lost acknowledgement response is resolved by another Google lookup.
6. Persist retry work when acknowledgement or store communication fails.
   `reconcilePurchases` runs every 15 minutes, processes at most 100 due tokens
   and stops starting work after four minutes. Active purchases are due for
   another check daily; transient failures use exponential backoff up to six
   hours. Outstanding acknowledgement work stays due after 60 seconds even
   through later lookup failures; the sweep cadence still applies unless a
   client/notification retry arrives sooner. An expired process lease is
   recoverable after a crash.
7. `playPurchaseNotification` receives one-time/voided notifications through a
   managed authenticated Pub/Sub trigger and rechecks Google. Notifications
   themselves never grant ownership. An authenticated full-void event creates
   a terminal revocation tombstone even if it arrives before the first purchase
   check or Google's lookup has expired/is stale. Duplicate delivery is idempotent, though
   sequential duplicates can cause another API call. Store-confirmed
   cancellation or fully refunded quantity revokes the token permanently.
   Recognized events fail for managed retry while processing is disabled;
   they are not silently acknowledged and discarded. Retry delivery is finite.

An API outage, permission error, missing token or expired lookup for a
previously granted purchase is **not** proof of a refund. It returns unavailable
and retains uncertainty. The client also re-verifies on restore; there is no
push channel that changes an offline device's local state immediately.

Google documents the [purchase resource](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.productsv2),
[lookup endpoint](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.productsv2/getproductpurchasev2),
[acknowledgement endpoint](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.products/acknowledge),
and [one-time purchase lifecycle](https://developer.android.com/google/play/billing/lifecycle/one-time).

## Trust, storage and privacy

The current app has no Mellowtock identity. The HTTPS verifier therefore accepts
a **bearer purchase token**, not a signed-in player identity. Restores from the
same Play account can reuse a valid token; rejecting all previously seen tokens
would break legitimate restoration. Anyone who steals a still-valid token can
present it to this endpoint. There is no claim that IP limiting, a public app
ID, or a client API key authenticates the buyer.

Optional App Check validation is implemented server-side with
`PURCHASE_REQUIRE_APP_CHECK=true`. Leave it false until a registered Android
Firebase app and the client `X-Firebase-AppCheck` header are implemented and
tested; the present Flutter client does not send that header. App Check limits
untrusted clients but does not bind a purchase to a player. Strong buyer-bound
replay prevention would require a separate account/identity design and
obfuscated account ID binding in the purchase flow.

Firestore is server-only. Document IDs hash package, product and token; raw
tokens are stored only where required for retries/rechecks, with indexing
disabled. `grantedAt`, authoritative state, acknowledgement work and timestamps
form the durable ledger. Active purchase evidence persists for restoration and
refund checks. Rejected/revoked tokens are cleared immediately, with terminal
ledger metadata scheduled for TTL deletion after 90 days. Never-granted records
expire after 30 days. Rate-limit records expire after one day. Firestore TTL
cleanup is asynchronous; provider backups/log retention need separate review.

Firestore's encryption at rest and IAM protect stored evidence; application
code does not encrypt individual tokens. The shipped client rules deny all
access. The Admin SDK bypasses rules, so restrict runtime IAM and operator
access. Do not grant the app access to this ledger. Do not export receipts in
support logs. Code logs only enumerated event names and aggregate counters;
Cloud Run, Firebase, Pub/Sub and Google API infrastructure can separately handle
request metadata. The studio/preview policy must be updated before deployment
and sales to describe actual purchase verification, token storage, providers,
retention, security and privacy-request handling.

## Local verification

Use Node.js 22 without changing the system-wide default. On a machine using
nvm, `nvm use 22` selects it for the current shell. From this directory:

```sh
npm ci
npm run check
npm test
npm audit --omit=dev
firebase emulators:exec --only firestore --project demo-purchase-verifier 'npm run test:firestore'
```

The integration suite refuses to connect unless `FIRESTORE_EMULATOR_HOST`
points at localhost. It uses a `demo-` project, synthetic test tokens, and
dedicated ports 8089/9159/4419/4519. It verifies real Firestore transaction
contention, lease ownership, shared rate caps, acknowledgement recovery after
a fresh service instance/lookup outage, and denial of unauthenticated ledger
reads/writes. Firebase CLI and a compatible Java runtime are needed for
the emulator; the current development machine already has the emulator JAR.
No store credentials or real purchase tokens are needed for these tests.

Unit/adapter tests cover pending, wrong product, quantity, consumed/rental/test
purchases, refund, duplicate restore, concurrent requests, stale leases,
acknowledgement retry, lost responses, storage failure and log redaction.
They do not certify actual Play account permissions or store behavior.

Dependencies are pinned in `package-lock.json`. The explicit
`@firebase/database-compat` 2.1.7 override retains Node 22 compatibility:
2.1.8 requires Node >=24.12 although the parent Admin SDK supports Node 22.
The service does not use Realtime Database. Revisit the override on upgrades;
do not upgrade the runtime or dependency graph without testing.

## Deployment prerequisites — not yet performed

Deployment adds potentially billable Functions, Firestore, Scheduler, Pub/Sub,
Artifact Registry and Secret Manager usage to the existing project. Get the
owner's concrete billing/configuration decision before creating these resources.
`minInstances: 0`, `maxInstances: 1` per function, bounded jobs and rate limits
reduce exposure; these are not a spending cap. Set budget alerts, API quotas
and monitoring. A public endpoint can still incur invocations and reads for
rejected traffic. Check current pricing and expected usage rather than promising
free operation.

Required external setup:

1. In the restored Play account, create the fresh app and upload the matching
   `com.mellowtock.games.pocketmayhem` AAB. Confirm Play accepts that package.
   Complete the payments profile for this account and publish a build containing
   the billing library to an internal track to enable product setup. The app's
   purchase UI can remain disabled during this initial upload.
   [Official billing setup](https://developer.android.com/google/play/billing/getting-ready)
   In **Monetize with Play > Products > One-time products**, create
   `pocket_mayhem_remove_ads` and a single **Buy** purchase option (suggested ID
   `buy`). Configure regions/prices and activate it; a draft option is not
   returned by billing queries. Keep the first Buy option's backwards-compatible
   setting and leave multi-quantity, rental, preorder and extra offers off.
   Establish license testers and the test track before purchase acceptance.
   [Official one-time product setup](https://support.google.com/googleplay/android-developer/answer/16430488?hl=en)
2. Select/confirm Blaze billing and the Firestore location. This configuration
   uses the default Firestore database. The bundled rules deny the entire
   database: review and merge them if the project later contains other data;
   never overwrite another application's rules blindly.
3. Enable the Play Developer API and Firebase deployment prerequisites. Create
   the dedicated runtime service account, grant appropriate Firestore access
   (`roles/datastore.user`) and only the secret access it needs. Do not grant it
   project Editor/Owner or download a JSON key. Google API authentication uses
   the runtime's Application Default Credentials.
4. In the **restored account's Users and permissions**, invite that service-account
   email. Under **App permissions**, select only the fresh Pocket Mayhem app and
   grant **View financial data** and **Manage orders and subscriptions**. The
   former is the app-scoped equivalent of the broader account permission named
   in Google's API setup guide. Keep account-wide financial/admin, release and
   policy permissions off. Do not authorize access to the older unrelated apps.
   No whole-developer-account/Cloud-project link is required.
   [Official API setup](https://developers.google.com/android-publisher/getting_started),
   [permission scopes](https://support.google.com/googleplay/android-developer/answer/9844686?hl=en)
5. Create the RTDN topic above. Grant **Pub/Sub Publisher on that topic only**
   to `google-play-developer-notifications@system.gserviceaccount.com`. Do not
   grant `allUsers` access. The Firebase trigger manages its event subscription;
   do not create a public HTTP RTDN endpoint. In the fresh app's **Monetize >
   Monetization setup > Real-time developer notifications**, enable notifications,
   enter the full topic name, choose **Get all notifications for subscriptions
   and one-time products**, send a test message, and save. Confirm delivery at
   the deployed managed trigger as well as the Console's publish-success message.
   [Official RTDN setup](https://developer.android.com/google/play/billing/getting-ready)
6. Provision the rate-limit salt using Secret Manager. Copy `.env.example` to
   ignored `.env.mellowtock`, confirm the service account, and keep
   `PURCHASE_SERVICE_ENABLED=false` for the first deployment. Configure the
   eventual App Check decision explicitly. Do not put secret material into
   environment files, Git, chat or screenshots.

After those steps are authorized and configured, from this directory:

```sh
# Pipes a newly generated secret directly to Secret Manager, without printing it.
openssl rand -hex 32 | firebase functions:secrets:set PURCHASE_RATE_LIMIT_SALT --data-file - --project mellowtock

# Review shared-database rules before this operation.
firebase deploy --only firestore:rules,firestore:indexes --project mellowtock
firebase deploy --only functions:purchase-verifier --project mellowtock
```

These commands do not deploy or modify the studio Hosting site. Ensure the
deployer has the necessary IAM/service-account impersonation permissions.
Firebase's CLI may provision required service agents and deployment resources;
review that scope before running it. Runtime configuration uses supported
[Firebase parameters and Secret Manager](https://firebase.google.com/docs/functions/config-env).

## Store acceptance and operations

Follow [ACCEPTANCE.md](ACCEPTANCE.md) for the exact billing-test build,
token-free deployment probe, live test matrix and evidence checklist.
The probe verifies HTTP wiring only; it cannot prove a purchase works.

Enable the service and test-purchase flag only for a controlled store test.
Verify successful purchase, pending payment, cancellation, wrong token,
duplicate delivery, concurrent restore, reinstall, acknowledgment loss,
revocation/chargeback, API outage and a forced process restart. Check the actual
Play acknowledgement state and RTDN delivery; do not use a successful synthetic
unit test as evidence that payments work. Google license-test acknowledgement
window is three minutes, while ordinary purchases have three days. Force
client recovery during fault tests and inspect Play's acknowledgement state;
the 15-minute scheduled sweep alone cannot satisfy the license-test window.
[Official test timing](https://developer.android.com/google/play/billing/test)

Before live sales, set `PURCHASE_ALLOW_TEST=false`, update policy/Data safety
answers, confirm required consent/account settings, and point the native
configuration at the actual HTTPS function URL. Keep ads/purchases disabled
until the whole path is verified. Test-mode purchase evidence is deliberately
not a production entitlement.

Monitor retryable/ack-pending records older than one hour, oldest `nextCheckAt`,
API permission/quota failures, scheduler failures and Pub/Sub retries. A growing
queue means the 100-record sweep is insufficient and needs an intentional
capacity change. Successful daily reconciliation can lag by more than a day
during outages or a backlog; do not promise instant refund propagation.

For a service incident, disable sales in the app distribution/configuration
process and set `PURCHASE_SERVICE_ENABLED=false` only if verification must stop.
This pauses reconciliation and causes recognized RTDN events to fail for
managed retry, subject to the deployed trigger's finite retry window. Existing
unacknowledged purchases still need intervention before Play's deadline.
Restore the service and verify the backlog promptly. Outages exceeding event
retention require an operational Play orders/voided-purchases review; no
automatic historical Voided Purchases API backfill is implemented. Do not
remove verified ownership merely because the service was temporarily unavailable.
