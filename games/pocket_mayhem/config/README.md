# Android monetization configuration

`android.pending.json` records the owner's public AdMob IDs and the current
app identity. Both ad flags are **false** and there is no verifier URL, so this
configuration cannot request ads or sell a product. `tools/build_release.sh ad-free`
uses it for the first public-release candidate; `preview` uses the same settings
for development acceptance. Ordinary Flutter builds also default to disabled ads
and purchases. No duplicate ad-free configuration is needed.

The ad-free UI hides the age prompt, age/ad-privacy settings, purchase offer and
Restore purchases. Privacy policy, Terms and Support remain available. The Dart
controller makes no ad, UMP or store calls in this mode, including when an age
choice was saved previously. Native SDKs and initialization providers remain
packaged; this is not a claim of zero SDK data processing or store approval.

| Setup | Status (Play checked 14 December 2026, AdMob settings reported 10 December) |
| --- | --- |
| Play developer account | Older account restored. The fresh Pocket Mayhem app uses the package below. |
| Android package | `com.mellowtock.games.pocketmayhem` |
| Remove Ads product | `pocket_mayhem_remove_ads`, active backward-compatible Buy option in 174 countries/regions |
| AdMob app and interstitial | Exact public IDs in `android.pending.json` |
| AdMob payments | Complete, confirmed by owner |
| High-engagement ads | Off, confirmed by owner |
| Console frequency cap | 4/day |
| Consent message | Draft saved; publication and device testing remain |
| Authorized sellers file | Live at https://mellowtock.web.app/app-ads.txt |
| App readiness and seller verification | Owner confirmed seller verification on 18 December. App readiness status still needs a Console check. |
| Purchase verifier | [Deployed for the internal billing test](../../../services/purchase_verifier/DEPLOYMENT.md) |

The console cap supplements the stricter in-app policy: first ten completions
protected; at least ten minutes of active play; four new completions and five
active minutes between ads; two/session and four per rolling 24-hour period maximum. Final exits,
retries, daily puzzles and replayed completions never invoke the ad hook. No banner,
rewarded or app-open units are required.

The internal billing candidate uses the deployed verifier. Exercise Play test
purchases, restoration and refunds, then finish publisher privacy messaging and
device consent tests for the ad-supported update. [Payment handoff](../../../services/purchase_verifier/DEPLOYMENT.md)

For the combined internal candidate and eventual rollout, use ignored `config/production.json`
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
Both `ad-free` and `preview` require explicit false ad flags and an empty verifier
URL. The checker rejects either ads flag or a billing endpoint in an ad-free
release. Build the first release with:

```sh
bash tools/build_release.sh ad-free
```

Its AAB, APK and exact build record are under `build/releases/ad-free/`, named
`pocket-mayhem-ad-free.aab`, `pocket-mayhem-ad-free.apk` and `manifest.json`.
This is an actual signed build, not a renamed test-ad artifact. Other modes stay
separate and do not overwrite the previously verified preview.

For later commercial acceptance, `android.ad-test.json` uses only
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
