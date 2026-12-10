# Android monetization configuration

`android.pending.json` records the owner's public AdMob IDs and the current
app identity. Both ad flags are **false** and there is no verifier URL, so this
configuration cannot request ads or sell a product. `tools/build_release.sh preview`
uses it to produce the signed, fully playable test build. Ordinary Flutter builds
also default to disabled ads and purchases.

| Setup | Status on 10 December 2026 |
| --- | --- |
| Play developer account | New account verified, current app is a draft; older account restoration pending |
| Android package | `com.mellowtock.pocketmayhem` |
| Remove Ads product | `pocket_mayhem_remove_ads`; chosen, not yet created in Play |
| AdMob app and interstitial | Exact public IDs in `android.pending.json` |
| AdMob payments | Complete, confirmed by owner |
| High-engagement ads | Off, confirmed by owner |
| Console frequency cap | 4/day |
| Consent message | Draft saved; publication and device testing remain |
| Authorized sellers file | Live at https://mellowtock.web.app/app-ads.txt |
| App readiness and seller verification | Pending published store listing and AdMob review |
| Purchase verifier | Implemented in `services/purchase_verifier`; not deployed |

The console cap supplements the stricter in-app policy: first ten completions
protected; at least ten minutes of active play; four new completions and five
active minutes between ads; two/session and four per rolling 24-hour period maximum. Final exits,
retries, daily puzzles and replayed completions never invoke the ad hook. No banner,
rewarded or app-open units are required.

After Play app/product creation, follow the [backend runbook](../../../services/purchase_verifier/README.md),
deploy the verifier, configure privacy messages, and exercise test-track purchases,
restoration, refunds and consent. Then create ignored `config/production.json`
with the real HTTPS endpoint and enable production advertising. The localized
price comes from Play; the app never invents a price or grants an unverified purchase.

The production gate intentionally rejects the pending file for its disabled
production flag and missing verifier URL:

```sh
python3 tools/check_release_config.py --config config/android.pending.json --source-only
```

Public AdMob IDs are safe to commit. Passwords, signing keys, purchase receipts,
service-account credentials and production private configuration are not.

## Dedicated acceptance builds

`AD_AUDIENCE=children_and_families` is required by all checked configurations.
The ordinary preview stays ad/sales disabled. `android.ad-test.json` uses only
Google sample IDs and enables no purchases. To test real store billing, copy
`android.billing-test.example.json` to ignored `android.billing-test.json` and
replace its endpoint with the deployed verifier. The example deliberately fails
validation. Billing-test builds disable all ads; Play license testers and backend
test-purchase acceptance must still be configured to avoid actual charges.

Run `bash tools/build_release.sh ad-test` or `billing-test` as appropriate.
Artifacts and hashes stay in ignored `build/releases/<mode>/`. See the
[release acceptance record](../docs/RELEASE_ACCEPTANCE.md) for the complete matrix.
Do not change only ANDROID_APPLICATION_ID: Gradle and the verifier allowlist must
match the final registered package. The checker rejects a config-only rename.
