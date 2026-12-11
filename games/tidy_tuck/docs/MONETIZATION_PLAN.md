# Tidy Tuck — Monetisation plan

Owner: Ganesh (MellowtockGames). Written 10 December 2026.

This plan covers how Tidy Tuck earns money without breaking what makes it
special: a calm, kind, family-safe puzzle game. It explains what is **built**,
what is **switched off on purpose**, and the exact steps to turn each part on.
Revenue figures below are an illustrative model, not a forecast.

> Policy and SDK rules change. The rules quoted here were re-read on
> 10 December 2026 from Google's own pages (links at the end). Re-check them
> before every monetised release.

## 1. Principles

1. **The game is complete without paying.** All 160 boxes and the Daily Tuck
   are free. Nothing is locked behind ads or money.
2. **Ads never interrupt a puzzle.** No banners. No ads at launch, at the start
   of a box, or mid-play. A full-screen ad can only appear at one natural break:
   after a new campaign box is tucked and the player taps **Next box**.
3. **Protect children before enabling ads.** The intended audience includes
   children and older players. Requests use child-directed treatment, no
   personalised ads, no advertising ID and a G maximum rating. Before a public
   ads build, implement and test the mixed-audience age screening required by
   Google's Families policy; universal child treatment does not replace it.
4. **One honest purchase.** A single one-time **Remove Ads** purchase. No coins,
   no gems, no subscriptions, no loot boxes, no "limited time" pressure.
   It sits in Settings behind a grown-up check, and is never pushed at children.
5. **Hints stay generous.** Hints refill for free (see section 5), so ads are
   never the only way forward.

## 2. Release sequence

| Release | Ads | Purchase | Why |
| --- | --- | --- | --- |
| **1.0 (launch)** | Off | Off | Build trust, ratings and reviews. AdMob's app review needs a live store listing first. Same path that Pocket Mayhem took. |
| **1.1 (monetised)** | Interstitials at natural breaks | Remove Ads | Once the AdMob app is approved, the purchase verifier is deployed and both are tested on a test track. |
| Later, optional | Opt-in rewarded hints | — | Only if real AdMob rewarded ads for this app can be closed within 5 seconds (section 4.3). |

Ads and purchase adapters exist, but a public monetised release still needs
mixed-audience safeguards and acceptance testing. Build switches alone do not
establish readiness. 1.0 uses `config/android.pending.json`, which switches
ads, rewarded hints and purchases off. Its ad-free flow does not ask for age.

## 3. What is built (code map)

| Piece | File | What it does |
| --- | --- | --- |
| Build switches | `lib/services/monetization/monetization_config.dart` | Reads public build defines. Ads need either test mode or a release build with real AdMob IDs, the `children_and_families` audience, *and* working billing. |
| Ad pacing rules | `lib/services/monetization/ad_policy.dart` | Decides if an interstitial may show (thresholds in 4.2). Pure Dart, unit-tested. |
| Child-safe ad requests | `lib/services/monetization/ad_privacy.dart` | Every request is tagged child-directed (`TagForChildDirectedTreatment.yes`, under age of consent) with max rating G. Loads interstitials and rewarded videos. |
| Consent | `monetization_controller.dart` | Google's User Messaging Platform (UMP), with the under-age-of-consent tag. Forms show only on Home or Settings, never during a puzzle. |
| Controller | `lib/services/monetization/monetization_controller.dart` | Loads ads, applies pacing, shows the opt-in video, runs the purchase, restores it, keeps verified ownership. |
| Purchase check | `purchase_verifier.dart`, `purchase_evidence.dart`, `purchase_store.dart` | Sends the Play purchase token to the server verifier. Ads stop only after the server says `valid`. |
| Grown-up gate | `lib/ui/grown_up_gate.dart` | A simple maths question before purchases, restore, privacy choices and support contact. Privacy policy and Terms open directly. This check is not verified age or parental consent. |
| Hint gift | `Progress.grantPurchaseBonus()` | Remove Ads also gives 15 hints, once. |
| Opt-in video | `lib/ui/puzzle/teach.dart` (`showOutOfHints`) | Only when hints run out: "Watch an ad for 2 hints", clearly labelled as an ad. Reward is granted only when the ad SDK confirms it. |
| Android manifest | `android/app/src/main/AndroidManifest.xml` | Removes `AD_ID` and Privacy Sandbox permissions. Delays AdMob measurement start-up. |
| Release gate | `tools/check_release_config.py` | Refuses a build whose settings don't match its mode (for example, test ads in production, sample IDs in production, rewarded hints in an ad-free build). |

## 4. Advertising

### 4.1 Families policy rules that shape the design

From Google Play's Families policy (re-read 10 December 2026):

- Apps that show ads to children or users of unknown age must use only
  **Families self-certified ad SDKs**, must not use interest-based ads or
  remarketing, and must show child-appropriate ad content.
- **Interstitial ads straight after launch are not allowed.**
- Ads that interfere with normal use or play, **including rewarded or opt-in
  ads, must be closeable after five seconds.**
- Ads must be clearly distinguishable from the game. Manipulative tactics to
  push ad views or purchases are not allowed.
- Child-only apps must not send the advertising ID (AAID) and should not
  request the `AD_ID` permission when targeting API 33+. Mixed-audience apps
  must not send it for children or unknown-age users.
- When serving ads to an audience that includes children and older users,
  implement age screening measures such as a neutral age screen. This is
  required by the full policy's Ads SDKs section, even if requests use child
  treatment for every player.

Tidy Tuck's future request policy remains **child-directed for every player**.
The current client has no age-screening flow, so public advertising must remain
off until appropriate mixed-audience handling is implemented and tested. Use a
neutral local age-range choice with no default adult answer; skipped or unknown
choices must not start ad requests. Verify the precise deployed SDK versions
against Google's current self-certified list. The manifest strips `AD_ID`.

### 4.2 Interstitial pacing (the only ad format at 1.1)

All of these must be true before an interstitial can show:

| Rule | Value |
| --- | --- |
| Where | Only after a new campaign box is tucked, when the player taps Next box |
| First-time protection | No ads until more than 10 boxes are tucked **and** 10 minutes of active play |
| Spacing | At least 4 new boxes and 5 active minutes since the last ad |
| Caps | At most 2 per session and 4 per rolling 24 hours |
| Never | At launch, mid-puzzle, when leaving to the shelf or home, after Daily Tuck, after a replayed box, or straight after an opt-in video |
| AdMob frequency cap | Also set 4/day in the AdMob console as a second safety net |

"Active play" only counts seconds when the player touched the screen in the last
45 seconds, so an idle phone never earns an ad. These are the same conservative
rules Pocket Mayhem uses (`ad_policy.dart`).

Expected effect: a player who tucks 6 boxes a day sees **0 ads on day one**
and about **1–2 ads a day** after that.

### 4.3 Opt-in rewarded hints (built, off by default)

When a player runs out of hints, the sheet can offer "Watch an ad for 2 hints".
It was tested on an Android 16 (API 36) emulator with Google's sample ads on
10 December 2026: the ad showed, the reward was granted only after the SDK
reported it, and the hint count went up by exactly 2.

**Why it stays off:** Families policy says opt-in and rewarded ads must be
closeable after five seconds. AdMob's standard rewarded units can run up to
30 seconds before they can be skipped. Turn on `ENABLE_REWARDED_HINTS` only if
all of these hold:

1. AdMob offers a rewarded format for this app that is closeable within 5
   seconds for child-directed requests (re-check AdMob's Families guidance).
2. A test-track build shows real ads from that unit, closeable within 5 seconds.
3. The Play listing and Data safety answers are updated.

Until then, the free hint refills are enough on their own.

### 4.4 What is never used

Banners, app-open ads, native ads mixed into the game, offerwalls, ads with fake
close buttons, mediation networks that are not Families self-certified,
personalised ads, and any SDK that tracks the player.

## 5. Hints (the free economy)

| Source | Amount |
| --- | --- |
| New player | 3 |
| Every 3 newly tucked boxes | +1 (up to 5) |
| Daily top-up | Back up to 3 each day |
| Remove Ads (one time) | +15 |
| Opt-in video (if ever enabled) | +2 |

Hints show one correct spot at a time and never solve the box. Using one only
costs the box's **Neat** star, which can be earned again later.

## 6. Remove Ads purchase

| Item | Value |
| --- | --- |
| Product ID | `tidy_tuck_remove_ads` (one-time, non-consumable) |
| What it gives | No interstitials ever on this Google account, plus 15 hints once |
| Suggested price | Around **US$2.99**; India around **₹149** (a proposal: set the real price in Play Console, the game shows the price Play returns) |
| Where | Settings → For grown-ups, behind the grown-up check |
| Restore | Settings → Restore purchases, also automatic on start-up |
| Verification | Server-checked. Ads stop only when the verifier says `valid`. Refunds and revocations bring ads back. |
| Play's fee | 15% on the first US$1M each year for developers enrolled in that tier (check current Play Console terms) |

### 6.1 Purchase verifier for Tidy Tuck

The studio already has a verifier in `services/purchase_verifier`. It is
written for Pocket Mayhem only (one package and one product, fixed in
`src/core.mjs`), and it is **not deployed yet**.

Recommended path for Tidy Tuck (do this when 1.1 is scheduled):

1. Make the package and product configurable (Firebase params such as
   `APP_PACKAGE`, `APP_PRODUCT`) instead of constants, keeping Pocket Mayhem's
   values as defaults. Keep a separate Firestore ledger per app.
2. Deploy a second copy (its own Functions codebase and function names, for
   example `tidyTuckVerifyPurchase`) with `com.mellowtock.games.tidytuck` and
   `tidy_tuck_remove_ads`, plus its own Real-time developer notifications topic.
3. Grant the runtime service account access in Play Console for this app only.
4. Put the deployed HTTPS URL into `config/production.json`
   (`PURCHASE_VERIFICATION_URL`) and run the billing test track
   (`config/android.billing-test.json`) with licence testers.

Follow the service's own `README.md`, `AGENTS.md` and `ACCEPTANCE.md`. Don't
deploy or enable paid cloud resources just to unblock the ad-free launch.

## 7. Illustrative revenue model

This is a sensitivity table for planning, not a promise. Assumptions:

- 1,000 daily active players, 70% India and 30% rest of world.
- Interstitials per active player per day: **1.2** (from the pacing in 4.2).
- Child-directed, non-personalised eCPM, assumed well below general market
  benchmarks: **US$0.50** (India) and **US$3.00** (rest of world).
  Public 2025 benchmarks for *personalised* interstitials are around US$14 in
  the US, and under US$1.50 in India. Child-directed traffic usually earns
  noticeably less. Replace these with AdMob's own benchmark report after launch.
- Remove Ads: 0.5% of monthly active players buy, at an average net
  US$1.50 after Play's fee and regional pricing.

| Line | Low | Middle | High |
| --- | --- | --- | --- |
| Blended eCPM | $0.60 | $1.25 | $2.00 |
| Ad revenue per day (1,000 DAU × 1.2 × eCPM / 1000) | $0.72 | $1.50 | $2.40 |
| Ad revenue per month | ~$22 | ~$45 | ~$72 |
| Remove Ads per month (3,000 MAU × 0.5% × $1.50) | ~$22 | ~$22 | ~$45 (1%) |
| **Total per 1,000 DAU per month** | **~$44** | **~$67** | **~$117** |

Read: ARPDAU of roughly **US$0.0015–0.004**. Revenue grows with players, so
the biggest lever is **growth and retention**, not more ads.

## 8. What to measure (without tracking players)

Tidy Tuck has no analytics SDK, on purpose. Use what the stores give you:

| Question | Where to look |
| --- | --- |
| Are people staying? | Play Console → Statistics: installs, uninstalls, user-acquisition, D1/D7/D30 retention, ratings |
| Is the game stable? | Play Console → Android vitals: crash rate (target under 1%), ANR rate (under 0.47%) |
| Are ads earning without annoying? | AdMob → reports: impressions per user per day (target 1–2), eCPM, match rate; and reviews mentioning ads |
| Does Remove Ads sell? | Play Console → Orders and Financial reports: conversion vs monthly active users |

Health targets for 1.1: rating at least 4.5 stars, D1 retention at least 35%,
D7 at least 12%, and no rise in uninstalls after ads switch on. If uninstalls
rise, loosen the pacing first (for example, 6 boxes between ads).

## 9. Step-by-step: turning on ads and Remove Ads (1.1)

**Before these account steps:** recheck the linked full Families policy,
implement and test mixed-audience age screening and unknown-age suppression,
and validate consent surfaces and real ad formats. The present ad-free release
does not establish that acceptance. Keep all monetisation switches off until
these requirements and the purchase acceptance below are complete.

1. **Wait for 1.0 to be live** on Google Play (needed for AdMob app review).
2. **AdMob**: create the app "Tidy Tuck" (Android, linked to the store
   listing). In App settings, set the **child-directed** treatment and max ad
   content rating **G**. Create one **interstitial** unit. Turn off
   high-engagement ads. Set a frequency cap of 4/day.
3. **Privacy messages**: in AdMob → Privacy & messaging, publish the GDPR
   message for this app (UMP). The game sends the under-age tag.
4. **app-ads.txt**: already live at `https://mellowtock.web.app/app-ads.txt`
   for the same publisher ID. No change needed if the publisher ID is the same.
5. **Play Console → Monetise → Products → In-app products**: create
   `tidy_tuck_remove_ads`, one-time, with the price you chose. Activate it.
6. **Verifier**: follow 6.1. Note its HTTPS URL.
7. **Config**: copy `config/production.example.json` to the ignored
   `config/production.json`. Fill in the real AdMob app ID and interstitial ID,
   and the verifier URL. Leave `ENABLE_REWARDED_HINTS` false.
8. **Check and build**: `bash tools/build_release.sh production`
   (runs `check_release_config.py` before and after the build).
9. **Test track**: upload to Internal testing. With licence testers, check the
   purchase, restore on a second device, refund (ads come back), and that ads
   only appear after more than 10 boxes, when tapping Next box.
10. **Store updates**: update the Data safety form (section 10), the listing
    text ("Contains ads", "In-app purchases") and the privacy policy. Tell
    existing players in the release notes that ads were added and Remove Ads
    is available.
11. **Production**: roll out to 20%, watch vitals and reviews for a week, then 100%.

## 10. Data safety answers by release

| Question | 1.0 (ad-free) | 1.1 (ads + Remove Ads) |
| --- | --- | --- |
| Collects or shares user data | No | Yes: the AdMob SDK collects device and app-interaction data for ads, fraud prevention and analytics. Check Google's current "AdMob data disclosure" page and copy its answers. |
| Advertising ID | Not used | Not used: permission removed, child treatment |
| Purchase history | No | Yes: the purchase token is sent to our verifier to confirm ownership. Not shared, not sold. |
| Encrypted in transit | — | Yes |
| Deletion requests | — | Email ganeshbhat051@gmail.com |
| Contains ads | No | Yes |
| Target audience | Includes children (Families program) | Same |

## 11. Risks and answers

| Risk | Answer |
| --- | --- |
| Policy rejection for ads | Only interstitials at natural breaks, never at launch. Child treatment, no AD_ID. Rewarded stays off until the 5-second rule is confirmed. |
| Players feel ads are greedy | Strict pacing, no ads in the first 10 boxes, Remove Ads at a fair one-time price, hints refill for free. |
| Child buys by accident | Grown-up gate, Play's own purchase confirmation, a single purchase only. |
| Fake purchase unlocks | Server verification; local evidence alone never stops ads. |
| Low eCPM for child traffic | Expected. Grow players. Remove Ads gives a second income stream. |

## Sources (re-read 10 December 2026)

- Google Play Families policy: https://support.google.com/googleplay/android-developer/answer/9893335
- Families Self-Certified Ads SDK program: https://support.google.com/googleplay/android-developer/answer/12918983
- Google Play ads policy: https://support.google.com/googleplay/android-developer/answer/9857753
- Google Ad Manager / AdMob Families settings (child treatment, max rating G): https://support.google.com/admanager/answer/9467073
- Interstitial eCPM benchmarks (Appodeal data, summarised by Adapty): https://adapty.io/blog/mobile-interstitial-ads/
- India eCPM ranges by network (CAS.ai): https://cas.ai/blog/
