# Remove Ads store acceptance

Status: the later monetized update is now in local preparation at the owner's
request on 11 December. Cloud provisioning/deployment and live store acceptance
remain incomplete. The ad-free first release, **1.0.0+5**, has
purchases disabled and its production submission is **In review**, according to
the owner's Play Console screenshot dated 10 December 2026. Review is not an
approval or public-availability claim. Cloud deployment and the following
commerce acceptance steps belong to a later monetized update; they are not prerequisites for the
initial game release.

Local implementation and simulated tests only. No deployed verifier,
real Play purchase, refund, acknowledgement or restore is certified by this file.
Keep purchases disabled until the evidence below is collected.

The earlier implementation/package-migration passed **26 unit/adapter/probe tests
and 4 Firestore emulator tests**. The 11 December local preparation now passes
syntax, **31 unit/adapter/probe/preflight tests and 4 Firestore emulator tests**;
the production-dependency audit reports zero known vulnerabilities. A read-only
check using existing Firebase authentication reports `billingEnabled: false`,
Firestore/Functions APIs disabled, and the intended runtime identity/topic absent.
See the [cloud readiness record](README.md#cloud-readiness-at-handoff). No cloud
resources, APIs, IAM or global authentication were changed.

## Prepare the actual account and service

1. Use the existing fresh Pocket Mayhem app in the owner's restored older Play
   account, package `com.mellowtock.games.pocketmayhem`. Its ad-free `1.0.0+5`
   upload has reached production review; plan a higher version code for the
   later billing-test build. The previous `com.mellowtock.pocketmayhem` draft
   remains a separate app. Neither the current submission nor account restoration
   proves that this app's payments profile, product or verifier is configured.
2. Create the one-time permanent `pocket_mayhem_remove_ads` product for that app.
   Create one Buy purchase option (suggested ID `buy`), keep its default
   backwards-compatible setting, and activate its intended regions and price. Do not
   configure rental, preorder, multi-quantity or consumption for Remove Ads.
   Complete the account's payments requirements and create an internal test
   release. Use adult-controlled test accounts for these payment exercises.
3. Complete the service prerequisites in [README.md](README.md): approved Blaze
   billing and database location, dedicated runtime identity, app-scoped Play
   API access, Secret Manager salt, Firestore rules/indexes, and authenticated
   Pub/Sub delivery. Deploy only after the owner authorizes those resources.
   Initially keep `PURCHASE_SERVICE_ENABLED=false`. No key file belongs in the
   app, repository, support conversation or test evidence.
   Run the local preflight with `--mode disabled` and use
   `PURCHASE_DEPLOY_MODE=disabled` for the initial function deployment, as shown
   in the README. It checks local configuration only, not cloud authorization.
4. Record the actual HTTPS function URL. Confirm its route without sending a
   purchase token, from this directory:

   ```sh
   node tools/probe_endpoint.mjs 'https://ACTUAL-VERIFIER-URL' disabled
   ```

   The probe checks method rejection, the configured disabled response and
   `Cache-Control: no-store`. It performs two HTTP requests, does not follow
   redirects, and never submits a valid purchase request. It cannot verify
   Play permissions, product configuration, persistence or acknowledgement.
5. For controlled license tests, deploy the service with
   `PURCHASE_SERVICE_ENABLED=true` and `PURCHASE_ALLOW_TEST=true`.
   Use `PURCHASE_DEPLOY_MODE=license-test` for this deployment; the hook rejects
   a mismatch between the selected mode and `.env.mellowtock`.
   Keep `PURCHASE_REQUIRE_APP_CHECK=false`: the client does not yet send an
   App Check token. Run the probe again with `enabled`; its empty POST must
   be rejected before any Play lookup or ledger write.
6. From `games/pocket_mayhem`, copy
   `config/android.billing-test.example.json` to the ignored
   `config/android.billing-test.json`. Replace `PURCHASE_VERIFICATION_URL`
   with the deployed URL, retain the correct product/package and keep both
   ad flags false. Build with:

   ```sh
   bash tools/build_release.sh billing-test
   ```

   Upload the resulting `build/releases/billing-test/pocket-mayhem-billing-test.aab`
   to the selected test track. Record its version, package and manifest hash.
   The endpoint is public configuration; never put credentials in its URL.
   After isolated billing succeeds, also prepare
   `config/android.monetization-test.json` from its matching `.example.json`,
   with the same verifier/product and Google's official sample ad IDs. Build
   with `bash tools/build_release.sh monetization-test` for combined acceptance:
   ownership uncertainty and verified Remove Ads must both suppress test ads.
   Keep the verifier in `license-test` mode for both client test modes. Preserve
   build 5 and use an unused higher version code for each distinct Play upload;
   do not upload different test bundles using an already consumed version code.
7. Add the tester to **license testing** and the app's **test track**, opt in,
   and install from Google Play for this acceptance pass. Confirm the purchase
   dialog shows the intended test account and a test payment method before
   proceeding. Track membership alone can result in real charges. Google also
   permits license-tester sideloads with the matching package, but that does
   not exercise this artifact's Play distribution path.
   [Official billing test setup](https://developer.android.com/google/play/billing/test)
8. Enable all RTDN notifications including one-time products and send the
   Console's test notification. Confirm delivery to the intended managed
   trigger; a test notification deliberately changes no entitlement.
   [Official RTDN configuration](https://developer.android.com/google/play/billing/getting-ready)

## Run and record the acceptance cases

Use a separate test purchase where a case changes payment state. The record
should contain build hash/version, device/OS, scenario, elapsed acknowledgement
time, expected/actual result and redacted screenshots. Keep tester emails,
order IDs, tokens, receipts and raw provider responses out of Git and public
screenshots. Inspect order status in the private Play Console when necessary.
Record backend state names and counts, not document IDs or evidence contents.

| Case | Action | Required observation |
| --- | --- | --- |
| Approved purchase | Use the approving test payment method from the grown-up purchase flow. | Localized price is displayed. Backend persists delivery, acknowledges the nonconsumable and returns valid; app shows ownership. Play confirms acknowledgement. No consume call occurs. |
| Duplicate delivery | Restore repeatedly, restart the app and retry an already acknowledged purchase. | Ownership remains, acknowledgement is not repeated unnecessarily, no second charge or duplicate grant occurs. |
| Cancel / decline | Cancel the dialog, then try a declining test payment method. | No grant or acknowledgement for a failed transaction; another attempt remains possible after the flow ends. |
| Pending → approved | Use a delayed test payment that eventually approves; background/reopen the app while pending. | No entitlement or acknowledgement while pending. A later purchase event or Restore verifies and grants only after purchase completes. |
| Pending → declined | Use a delayed declining test payment. | No entitlement or acknowledgement; final declined state does not leave a permanent busy purchase UI. |
| Connection loss | Lose connectivity after payment starts; reopen and Restore after reconnecting. | No unverified grant or duplicate payment. A purchased transaction is verified and completed on recovery. |
| Restore / reinstall | Reinstall through Play on the same purchasing account and Restore. Also check a second device using that account. | Verified ownership returns. Local preferences alone never grant ownership. Empty or late store callbacks do not imply a refund. |
| Verifier outage | In the controlled test environment, temporarily deny verification, then restore service and use Restore. | No unverified grant or acknowledgement. Purchase entry stays unavailable while ownership is uncertain. Existing verified ownership is not removed solely because a request fails. Recovery finishes the transaction. |
| Acknowledgement uncertainty | In an isolated integration environment, interrupt a server response after durable delivery; use the included failure tests for deterministic acknowledgement faults. | Retry reads Play's acknowledgement state; it never consumes or charges again. Ledger retains `ackPending` through later lookup failures and process restart. Do not install a fault-injection endpoint in production. |
| Refund and revoke | Use Play Console to refund **and revoke** the test purchase; verify notification delivery, then Restore while online. | Backend records terminal revocation; the app clears that purchase after verification. An offline device is not promised immediate revocation. |
| Replacement purchase | After revocation, buy again, then repeat restoration. Exercise delayed old-token revocation in the deterministic client tests. | Replacement ownership survives a late revocation for the old token. |
| Combined ad/purchase behavior | In the `monetization-test` build, use only official sample ads; test an eligible Next before purchasing, during verification, after verified ownership and after same-account reinstall/restore. | Unknown/pending ownership never shows an ad. Verified ownership disposes any loaded ad and suppresses later requests/shows. The ordinary campaign opening/session/day limits remain intact; do not add an ad-frequency bypass to a store build. |
| Retryable RTDN | In a controlled test window, disable processing, issue a refund/revoke, then promptly re-enable. | Recognized event fails for retry while disabled; after recovery it revokes. Malformed/unrelated events are discarded without exposing receipts. |
| Unknown ownership | Delay the restored-purchase batch or verification and try opening the purchase entry. | No new purchase or forced ad is offered while ownership is unresolved. Remaining unverified tokens retain uncertainty even if another token verifies. |

License-test purchases can be refunded after **three minutes without
acknowledgement**. Watch the clock during fault tests: trigger Restore/recovery
promptly, inspect the actual Play order, and record any automatic refund as a
failed acceptance case rather than a successful recovery. The 15-minute sweep
is background recovery and cannot satisfy that test window alone.
[Official acknowledgement test timing](https://developer.android.com/google/play/billing/test)

For ordinary purchases, Play's acknowledgement deadline is three days. If a
legitimate paid order cannot be fulfilled and is intentionally rejected,
withhold acknowledgement and promptly refund and revoke it through the
authorized operator workflow. The service does not automatically refund
arbitrary unverified tokens or provide an orders/refund endpoint.
[Official purchase lifecycle](https://developer.android.com/google/play/billing/lifecycle/one-time)

The local suite covers native non-OK completion responses, HTTP failures,
unsafe verifier URLs, malformed/oversized server replies, invalid cached
evidence, replacement-token revocation ordering and multiple unresolved tokens.
The Firestore emulator covers real transaction contention, denied client access
and recovery through a new service instance. These are reproducible regression
checks, not substitutes for the live cases above.

## Release and incident decisions

Acceptance remains incomplete until the deployed service and a Play-installed
build pass the live matrix with recorded evidence, including acknowledgement,
reinstall/restore and refund/revocation. Passing local tests or an HTTP probe
does not authorize enabling sales. Keep this first ad-free release independent
of the deferred commerce work; do not deploy resources to complete its review.

Before live sales, set `PURCHASE_ALLOW_TEST=false`, use the production build
mode/config, deploy the verifier with `PURCHASE_DEPLOY_MODE=production`, and
repeat a deliberately authorized real payment/refund check.
License-test evidence is deliberately not a production entitlement. Update
the privacy policy and Play Data safety for purchase-token processing and
retention, and finish the children's/families audience and purchase-flow review.
App audience approval, advertisement readiness and purchase acceptance are
separate release checks; a passing purchase test enables none of them by itself.

Monitor acknowledgement-pending age immediately during tests, and alert on
production backlog, permission failures, failed scheduled sweeps and Pub/Sub
retry age well before the purchase deadline. Active verified tokens are
rechecked daily; no instant push revocation is implemented. Record the actual
event delivery/retry window of the deployed Firebase v2 trigger and recover
within it. Failed events are retried only for a finite period and invocations
may incur charges. If an outage exceeds that window, reconcile Play orders/
voided purchases operationally; there is no automatic historical Voided
Purchases API backfill in this service.
[Firebase event retry behavior](https://firebase.google.com/docs/functions/retries)

Disabling service processing does not stop the Play acknowledgement clock,
freeze incoming purchases or make retries free. Stop new sales through the
distribution/product configuration where needed; promptly restore verification
or resolve affected orders. Retain the durable ledger, private purchase
evidence and restricted IAM during recovery. Do not delete records or toggle
local entitlement flags to simulate an acceptance pass.
