# Pondchime · future advertising plan

**Proposal dated 18 December 2026.** [Version 1](RELEASE.md) ships without
advertising, billing, consent or analytics SDKs. It has no age question, ad
placements or store controls. Revisit this plan after the public ad-free game
has real player feedback. No ad unit, consent message, purchase or ad delivery
is claimed here.

## One place for an ad

The player closes a new campaign loop, hears the whole tune and watches the
otter sail. Save the win, unlocks and song first. Leave the result on screen.
If eligible, label the result's finish action **Finish · short ad break**
and explain that the pond map follows. Keep **Listen again** and system Back
available and ad-free. After the break, return to the map. Starting a new pond
always starts play directly. If no ad is ready, finish immediately.

No launch, resume, onboarding, mid-loop, failure, retry, hint, undo, replay,
daily remix, songbook, settings, back, exit or new-pond ads. No banners,
rewarded placements, ad walls, forced waits or incentives to watch. A missed
break expires when the result closes. Never cover a newly opened screen with
a late ad. Follow the [Play Ads policy](https://support.google.com/googleplay/android-developer/answer/9857753?hl=en)
and [AdMob placement guidance](https://support.google.com/admob/answer/6201362?hl=en).

## Frequency to test

The first trial deliberately allows a few more breaks than the studio's
[earlier plan](../../tidy_tuck/docs/MONETIZATION_PLAN.md). These are local
ceilings for Pondchime. They carry no revenue or retention prediction.

| All applicable conditions must pass | Earlier games' plan | Pondchime proposal |
| --- | --- | --- |
| Earliest first break | More than 10 distinct wins and 10 active minutes | 8 distinct new campaign wins and 10 active minutes |
| Spacing from last break | 4 new wins and 5 active minutes | 3 distinct new campaign wins and 4 active minutes |
| Maximum per session | 2 | 3 |
| Maximum per rolling 24 hours | 4 | 5 |

- Start both first-break counters at zero on first use of the advertising
  version, including upgrades. Count a pond once, when a previously unsolved
  campaign ID is successfully saved. Old clears and repeat solutions earn no
  credit. Once the player finishes the campaign, listening and replays stay quiet.
- Count foreground campaign-solving time with a monotonic clock. Count only
  intervals within 45 seconds of a board input. Exclude time spent paused,
  idle, navigating, listening to playback, in consent or viewing an ad.
  A session ends after 30 consecutive minutes away or inactive. Persist
  session state across a quick restart. Retain spacing across sessions.
- Keep timestamps locally for a rolling 24 hours. Reserve a slot and reset
  spacing atomically just before showing. Even a failed show consumes that
  slot. Discard stale ads and ignore duplicate callbacks. If timing, storage
  or eligibility is uncertain, skip. Recheck age, consent, current result and
  any ownership state immediately before showing. Never defer a missed show
  to another action. Add an [AdMob app cap](https://support.google.com/admob/answer/6244508?hl=en)
  of five a day as a backstop. Server-side caps can lag.

For a fresh session with no prior breaks, new wins 8, 11 and 14 at active
minutes 10, 14 and 18 could each qualify. Win 17 at minute 22 cannot. A later
session can have at most two further breaks until the oldest leaves the
24-hour window. Finishing 20 ponds in nine minutes qualifies for zero breaks.

## Before making requests

1. **Identify this app.** Create a separate AdMob Android app and standard
   interstitial unit. Link the confirmed public package. Check the public
   developer website, seller line at `https://mellowtock.web.app/app-ads.txt`,
   [app verification and readiness approval](https://support.google.com/admob/answer/14538460)
   for Pondchime individually. Another game's approval cannot establish these.
2. **Protect the mixed audience.** Review [Play Families](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en)
   for ages 6+ and relevant regional requirements. Before any advertising
   initialization or consent request, offer a neutral age-band screen with
   equally presented choices, no default adult answer, no date of birth and
   a skip option. Store only a local band. Allow changing it. Unknown or skipped
   means no ads. Keep play available. A local choice cannot verify age or
   establish parental consent.
3. **Limit data and content.** Check each resolved native version against the
   [Families self-certified SDK list](https://support.google.com/googleplay/android-developer/answer/12955712).
   Use no mediation or partner bidding. Remove advertising ID and unnecessary
   Privacy Sandbox permissions. Inspect startup, provider behavior and actual
   traffic for prohibited identifiers, including AAID. Require child treatment,
   a G content ceiling, no interest-based ads and no remarketing for all bands.
   Set [request configuration](https://developers.google.com/admob/flutter/targeting)
   before Mobile Ads initialization. Verify the chosen plugin supports the
   current `AgeRestrictedTreatment.child` setting.
4. **Handle consent separately.** Publish region-appropriate messages against
   this app's ID. Update [UMP](https://developers.google.com/admob/flutter/privacy)
   at each eligible launch, present required forms outside play, and provide
   visible privacy options whenever required. Use the [separate UMP under-age
   flag](https://developers.google.com/admob/flutter/privacy/gdpr) for under-18
   choices. UMP does not forward it to ad requests. Adults follow the applicable
   regional message flow. Require successful checks and `canRequestAds()` before
   loading. Suppress requests on errors or unresolved legal requirements.
   Dispose of existing ads on age, consent or entitlement changes.
5. **Verify actual dismissibility.** Disable [high-engagement ads](https://support.google.com/admob/answer/15525707?hl=en)
   for this app. Standard interstitial skip time can still involve multiple
   exit steps. Require a clear way to dismiss by five seconds across every
   served format. Reject misleading close controls, inappropriate creatives
   and surprise placements. Keep ads off when compliance is uncertain.
6. **Update disclosures before distribution.** Review SDK data flows and
   storage, including consent state and pacing. Update the in-game and
   public policies, Play ads and advertising ID declarations, Data safety,
   audience, IARC, listing copy and What's New. Explain the change to existing
   players. Preserve accurate disclosures for installed ad-free versions.

## Optional one-time Remove Ads

If adopted, create a Pondchime-only nonconsumable and isolated verifier
configuration. Keep purchase and restore behind a grown-up check, display
Play's localized price and keep policy access direct. Follow [Play verification
and acknowledgement](https://developer.android.com/google/play/billing/security).
Grant ownership only after server validation of this package, product, token
and completed purchase. Retain evidence privately. Suppress requests and drop
cached ads for verified owners and during pending, unknown, reconnection or
restore states. Preserve offline play and honor existing verified owners.

Before enabling that offer, use authorized adult license testers for Play
checkout, acknowledgement, cancellation, pending payment, offline recovery,
same-account reinstall and restore, and separate-account isolation. Confirm
suppression across eligible breaks. Test revocation only on a confirmed test
order, verify server state and resume ordinary spacing after revocation. Never
reuse another game's service endpoint, receipts, keys or acceptance evidence.

## Release checks and recovery

- [ ] Unit-test boundaries at 7/8 wins, 599/600 active seconds, 2/3 subsequent
  wins, 239/240 seconds, session and rolling caps, midnight, clock changes,
  idle time, restarts, duplicate wins, corrupt data and delayed callbacks.
- [ ] Use [official test units or registered test devices](https://developers.google.com/admob/flutter/test-ads)
  for development. On a real phone and an internal Play upgrade from v1,
  repeat the loop with sound on and muted. Verify timing, skip/close, audio
  focus, save integrity, no-fill, offline, backgrounding, withdrawal, unknown
  age, underage, adult regional forms and all excluded screens. Never solicit
  or create live clicks or impressions for testing.
- [ ] Keep sample and production configuration separate. Verify the signed
  production bundle, actual app ID, unit, consent publication, no forced test
  geography and no debug overrides. Record SDK versions, evidence and gaps in
  [the log](STATUS.md). Sample delivery, seller verification and actual
  production delivery are separate observations.
- [ ] After acceptance and release authorization, use a [staged update](https://support.google.com/googleplay/android-developer/answer/6346149?hl=en).
  Start at 5%, then consider 25%, 50% and 100% after reviewing each cohort's
  Android vitals, support and reviews, available aggregate return measures
  and organic delivery reports. Small samples cannot establish retention.
  Pause expansion while evidence is sparse. Revert to earlier pacing or
  remove ads if breaks spoil listening or discourage play.
- [ ] Halt immediately for a privacy or child-safety issue, surprise placement,
  failed dismissal, lost song, crash regression or ad shown to a verified
  owner. Halting leaves existing installs in place. Prepare a higher-code
  ad-disabled build preserving progress and ownership, verify the upgrade
  and update disclosures. For urgent suppression review available AdMob
  controls with the publisher. [Removing a unit](https://support.google.com/admob/answer/3125713)
  is irreversible and requires explicit authorization. Record the incident,
  scope, mitigation and regression evidence before considering a restart.
