# Android monetization configuration

`android.pending.json` records the owner's public AdMob IDs and the chosen permanent
app identity. Both ad flags are **false** and there is no verifier URL, so this
configuration cannot request ads or sell a product. `tools/build_release.sh preview`
uses it to produce the signed, fully playable test build. Ordinary Flutter builds
also default to disabled ads and purchases.

| Setup | Status on 9 December 2026 |
| --- | --- |
| Play developer account | Verified; game app creation is the next account step |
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
