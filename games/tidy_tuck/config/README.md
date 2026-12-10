# Build configurations

Each JSON file is passed to the build as public `--dart-define` values by
`tools/build_release.sh <mode>`. `tools/check_release_config.py` refuses a file
that doesn't match its mode, before and after the native build.

| Mode | File | Ads | Rewarded hints | Purchases |
| --- | --- | --- | --- | --- |
| `ad-free` / `preview` | `android.pending.json` | Off | Off | Off |
| `ad-test` | `android.ad-test.json` | Google **sample** ads | Sample unit | Off |
| `billing-test` | `android.billing-test.json` (ignored; copy the example) | Off | Off | On, with a real verifier URL |
| `production` | `production.json` (ignored; copy the example) | Real AdMob IDs | Off unless approved | On |

`android.pending.json` uses Google's public sample AdMob **app** ID because
Tidy Tuck has no AdMob app yet; ads are off, so no request is ever made.
Replace it with the real app ID when the AdMob app exists
(docs/MONETIZATION_PLAN.md §9).

All files require `AD_AUDIENCE = children_and_families`, the package
`com.mellowtock.games.tidytuck` and the product `tidy_tuck_remove_ads`.
