# Purchase verifier working context

Read the root [AGENTS.md](../../AGENTS.md), [README.md](README.md) and
[ACCEPTANCE.md](ACCEPTANCE.md) before changing this service. The repository's
[project handoff](../../docs/PROJECT_HANDOFF.md) and
[decision record](../../docs/DECISIONS.md) hold the global handoff and
product decisions; this file covers purchase verification only.

## Current scope and authority

Pocket Mayhem `1.0.0+5` is an ad-free release with purchases disabled. The owner's
Play Console screenshot dated 10 December 2026 shows its production submission
**In review**, not approved or publicly live. The restored older Play account
now contains the fresh app `com.mellowtock.games.pocketmayhem`. The separate
`com.mellowtock.pocketmayhem` draft and two unrelated older apps are outside scope.

This service is implemented and locally tested, but has not been deployed or
granted Play API access by this work. No real purchase, acknowledgement, refund
or restore has passed acceptance. Backend deployment and commerce are explicitly
deferred to a later monetized update, not prerequisites for the current release.

On 11 December the owner requested preparation of that monetized update and
said Blaze was being enabled. Local fixes/tooling/tests and read-only cloud
discovery are authorized; cloud mutations/deployment have not been performed.
The fresh check using existing Firebase authentication found project active,
`billingEnabled: false`, Firestore/Functions APIs disabled, and exact runtime
identity/topic GETs returning 404. Database location and deployed functions remain
uninspected because their APIs are disabled. This supersedes the earlier gcloud
access failure; do not switch global authentication. Confirm billing/database
choices and cloud scope before the dependent operations. Do not introduce
repeated approval prompts for already authorized local work or expand this
Pocket Mayhem verifier to Tidy Tuck without a separate design/instruction.

## Source map

| File | Responsibility |
| --- | --- |
| `src/index.mjs` | Firebase v2 wiring, deployment parameters and runtime limits; exports `verifyPurchase`, `playPurchaseNotification`, `reconcilePurchases`. |
| `src/core.mjs` | Fixed package/product, request and Play-result validation, `PurchaseService.verify`/`reconcile`, HTTP and RTDN handlers. |
| `src/firestore-store.mjs` | Durable ledger, transaction leases/fencing, shared rate limits, due-work query and retention metadata. |
| `src/google-play.mjs` | ADC-authenticated Google product-v2 lookup and nonconsumable acknowledgement; bounded calls and sanitized failures. |
| `firebase.json` | Dedicated function codebase, deployment hooks, Firestore files and local emulator ports. |
| `firestore.rules`, `firestore.indexes.json` | Deny client ledger access, omit raw-token indexing and configure TTL fields. Rules cover the entire default database. |
| `.env.example` | Nonsecret deployment parameters; copy only to ignored `.env.mellowtock` for authorized setup. |
| `tools/probe_endpoint.mjs` | Token-free HTTPS wiring probe; never evidence that billing works. |
| `tools/check_deploy_config.mjs` | Offline configuration guard invoked by the function predeploy hook; exact project, runtime identity, env file and disabled/test/live mode. |
| `test/*.test.mjs` | Deterministic core, Google adapter and probe regressions. |
| `test/firestore.integration.mjs` | Real local-emulator contention, lease fencing, rate limiting, recovery and client-denial checks. |

The Flutter side is under
`../../games/pocket_mayhem/lib/services/monetization/`. Read its store, evidence,
verifier and controller before changing the wire contract; coordinate client
changes with that owner. Do not silently change accepted request fields,
statuses or entitlement semantics.

## Configuration and trust boundary

- Fixed project `mellowtock`, public number `606932787459`, region `asia-south1`,
  Node 22, product `pocket_mayhem_remove_ads`, entitlement `remove_ads`.
- Intended runtime identity:
  `purchase-verifier@mellowtock.iam.gserviceaccount.com`. Intended RTDN topic:
  `projects/mellowtock/topics/pocket-mayhem-play-purchases`.
- `PURCHASE_SERVICE_ENABLED=false`, `PURCHASE_ALLOW_TEST=false` and
  `PURCHASE_REQUIRE_APP_CHECK=false` are safe defaults. The current client sends
  no App Check header; enabling enforcement without client work breaks purchases.
- `PURCHASE_SERVICE_ACCOUNT` selects the dedicated runtime identity.
  `PURCHASE_RATE_LIMIT_SALT` belongs only in Secret Manager. Client public defines
  are `PURCHASE_VERIFICATION_URL` and `REMOVE_ADS_PRODUCT_ID`; never confuse the
  endpoint name with `PURCHASE_VERIFIER_URL`.
- The predeploy hook requires command-scoped `PURCHASE_DEPLOY_MODE=disabled`,
  `license-test` or `production`. Store only the four runtime parameters in
  `.env.mellowtock`; no competing `.env` files or shell purchase overrides.
  A preflight pass is not cloud/store acceptance and must not be bypassed.
- Public IDs and an HTTPS endpoint are not secrets. Purchase tokens, receipts,
  private order/tester details, salt and credentials must never enter Git,
  client builds, logs, screenshots or support transcripts. No JSON service-account
  key is needed: use runtime Application Default Credentials.
- Future IAM: runtime Firestore access (`roles/datastore.user`), only its required
  secret access, and Play app-scoped **View financial data** plus **Manage orders
  and subscriptions** for Pocket Mayhem only. No project Owner/Editor, unrelated
  app access or account-wide financial/admin privileges. Grant the Google Play
  notification service account publisher access to the RTDN topic only.

## Invariants to preserve

Grant only after authoritative Play verification for the exact permanent,
single-quantity product and successful/already-complete acknowledgement. Persist
delivery and pending acknowledgement before the acknowledgement call. Never
consume Remove Ads, accept a client entitlement flag, or grant from a notification
alone. Test purchases are rejected outside explicit test configuration.

Preserve transactional leases and stale-writer fencing. Pending acknowledgement
must survive lookup outages, unknown Play responses and process restarts. A
trusted full-void notification is terminal even before first verification;
missing/expired API data alone is not revocation of a previously granted order.
The replacement-purchase client flow must survive delayed old-token revocation.

The endpoint accepts bearer purchase tokens; it does not authenticate a player
or prevent all stolen-token replay. App Check is not buyer identity. Keep the
HTTP schema, body/token limits, no-store responses, fixed product/package,
sanitized logs and managed authenticated RTDN boundary. Do not add a public
HTTP endpoint accepting arbitrary notification JSON or a production fault switch.

Active tokens stay in the server-only ledger for restore/refund checks. Revoked
or rejected raw tokens are cleared; terminal metadata has a 90-day TTL,
never-granted records 30 days and rate counters one day. TTL is asynchronous.
Preserve ledger state during incidents; never delete it to make a test pass.
Review privacy disclosures and actual provider retention before deployment.

## Local checks and recorded evidence

Run from this directory with Node 22 and a compatible JDK, using shell-local
tool selection rather than global setting changes:

```sh
nvm use 22
# Current development Mac; use the installed compatible JDK on other hosts.
export JAVA_HOME="$HOME/Library/Java/JavaVirtualMachines/corretto-17.0.14/Contents/Home"
npm ci
npm run check
npm test
npm audit --omit=dev
firebase emulators:exec --only firestore --project demo-purchase-verifier 'npm run test:firestore'
```

The previous implementation/package-migration run passed syntax checks,
**26 unit/adapter/probe tests and 4 Firestore emulator tests**. The 11 December
preparation reran syntax, **31 unit/adapter/probe/preflight tests and 4 Firestore
emulator tests**, all passing, with zero known production-dependency audit findings.
The development Mac already has Node 22, JDK 17 and the emulator
JAR. Integration tests require a localhost `FIRESTORE_EMULATOR_HOST`, use a
`demo-` project and synthetic tokens, and need no store credentials. Never aim
them at the real Firestore database. Keep the lockfile and the documented Node
22 compatibility override until upgrades are verified.

## Future deployment and acceptance

Start at [README deployment prerequisites](README.md#deployment-prerequisites--not-yet-performed)
and then [ACCEPTANCE.md](ACCEPTANCE.md). Use the existing project/app, verify
current CLI access without exposing tokens, and inventory existing resources
before creation. Review the default database's rules before any deploy: these
deny-all rules must not overwrite unrelated application rules blindly. Keep
Hosting deployment separate from this function codebase.

Functions, Firestore, Scheduler, Pub/Sub, Artifact Registry and Secret Manager
can incur costs. Zero minimum instances, per-function maximum instances and
request limits are not spending caps; denied traffic and retries can still cost
money. Preserve bounded reconciliation and review budgets/quotas/monitoring.
The 15-minute sweep cannot meet the three-minute acknowledgement window of
license tests by itself; recover through client/notification retries promptly.
Ordinary purchases have a three-day acknowledgement deadline. Managed RTDN
retries are finite; there is no historical Voided Purchases API backfill.

Acceptance requires a real deployed verifier, configured product/permissions,
Play-installed test build, recorded purchase/acknowledgement/restore/refund
results and an intentionally authorized real-payment check before live sales.
An HTTP probe, unit suite, SDK sample or successful app submission is insufficient.
Update the current ad-free privacy/Data safety disclosures before processing
purchase evidence. Disabling the service does not stop sales or the acknowledgement
clock. Follow the incident runbook, retain the ledger and resolve affected orders.
