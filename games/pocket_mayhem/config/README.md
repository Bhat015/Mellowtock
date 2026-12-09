# Pending Android monetization setup

`android.pending.json` records the public AdMob identifiers supplied by the
owner. Both production and test advertising flags are explicitly **false**.
No build script loads this file automatically. Ordinary development builds keep
their existing defaults; this is not a completed production configuration.

| Recorded AdMob setup | Value |
| --- | --- |
| App | Pocket Mayhem, Android |
| Ad format | Ordinary interstitial |
| Unit name | `pocket_mayhem_android_level_complete` |
| Console frequency cap | 4/day |
| App and unit IDs | Exact values in `android.pending.json` |
| Payments | Incomplete |
| High-engagement setting | Not yet confirmed |
| Consent/privacy messaging | Not yet confirmed |

The console cap does not replace the application's stricter combination of
new-player protection, active-play timing, new-completion intervals, session
limits, and rolling 24-hour limits. No rewarded, banner, or app-open units are
configured or required by the current implementation.

The pending file intentionally omits `ANDROID_APPLICATION_ID`,
`REMOVE_ADS_PRODUCT_ID`, and `PURCHASE_VERIFICATION_URL`: the permanent store
package, active Remove Ads product, and deployed verifier have not been
confirmed. Add those values after their setup is complete. The generic
`production.example.json` remains unchanged.

Before enabling production advertising, complete the account/payment and app
readiness steps, confirm the ad experience and consent setup, establish the
permanent package and store product, deploy real store-backed purchase
verification, and pass native ad/purchase/consent tests and release checks.
The final-level ad-hook discrepancy is also pending; see
[Monetization and release](../docs/MONETIZATION_AND_RELEASE.md).

The existing release preflight is expected to reject this pending file:

```sh
python3 tools/check_release_config.py --config config/android.pending.json --platform android --source-only
```

Rejection should identify the disabled production flag and the missing package,
product, and verifier. Valid ID formatting is not evidence of a live ad request,
account approval, completed payment setup, or production readiness. AdMob IDs are
public identifiers; never add account passwords, signing secrets, or service
credentials to these files.
