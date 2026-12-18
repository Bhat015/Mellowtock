# Pondchime · Android release plan

**18 December 2026 · planning record.** The first public version is free,
single-player and ad-free. [Progress](STATUS.md) records what has actually
happened. These checks apply to the precise version being submitted. Recheck
the linked Google guidance and the Console dashboard before uploading.

## 1. Establish the app identity

- [ ] Use the restored older **MellowtockGames** account. Check verification,
  [trader status and applicable regional prompts](https://support.google.com/googleplay/android-developer/answer/18100766)
  with the account holder's actual information. Keep private details out of Git.
- [ ] Create a new free Game in English. Use **Pondchime** and the proposed
  release ID `com.mellowtock.games.pondchime`. Check name conflicts and confirm
  [package registration in Play Console](https://developer.android.com/developer-verification/guides/google-play-console).
  A source identifier does not reserve a listing. Keep the release ID stable
  once registered. Debug installs use the suffix `.debug` and separate storage.
- [ ] Choose Puzzle and only applicable tags available in Console. Use
  `ganeshbhat051@gmail.com` for public support and `https://mellowtock.web.app/`
  for the listing's developer website. Review selected territories, device
  categories, distribution settings and pricing explicitly for this game.

## 2. Prepare the candidate

- [ ] Freeze pond IDs, note assignments, daily generation rules and save format.
  From `games/pondchime`, use the pinned Flutter toolchain, locked dependencies
  and process-local JDK 17. Run `flutter analyze`, `flutter test` and the content
  checks. Record tool versions, test counts, failures and fixes.
- [ ] Provision a dedicated upload key outside Git under
  `~/.mellowtock/signing/`, protect credentials, verify an encrypted recovery
  copy and confirm release builds fail on missing signing configuration.
  Record the public upload certificate SHA-256. [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756?hl=en)
  uses a separate distribution identity for Play installs.
- [ ] Allocate an unused increasing version code. Build the signed release AAB
  for Play and APK for local tests from the same source and settings. Preserve
  both privately by version. Verify both signatures, release ID, versions, SDK
  levels, permissions and absence of debugging or test switches in the artifacts.
  Record sizes and SHA-256 digests. Keep the mapping and native symbols.
- [ ] Meet the [phone target API requirement](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)
  (36 or later at this review). Check 64-bit libraries, bundle alignment,
  APK ZIP and native ELF alignment, then run on a verified
  [16 KiB page system](https://developer.android.com/guide/practices/page-sizes).
  Review [Play technical thresholds](https://support.google.com/googleplay/android-developer/answer/17492799),
  including memory and applicable DEX requirements scheduled for 15 February 2027.

## 3. Test what players receive

Use a dedicated emulator and a physical Android phone, including a modest
device. Record the build, device, OS, page size and outcome for each run.
Follow the [studio device rules](../../../AGENTS.md). Verify the serial and
AVD name immediately before any destructive test. Keep native, browser and
widget results separate. Repeat critical checks from a Play-installed build.

| Check | Pass condition |
| --- | --- |
| Fresh launch in airplane mode | Play is available with no sign-in, ads, purchase, age or consent screen. No permission prompt interrupts play. |
| Learn and solve | A newcomer completes a closed loop. The otter and notes match the path. A crossing, missed firefly, enclosed moth or skipped required flower gives clear, recoverable feedback. |
| Accessibility | Complete a pond muted and with reduced motion. Verify visible cues, tap targets, text scaling and safe areas on narrow phones and larger screens. Check audible notes with sound on. |
| Progress and audio | Finish a new pond, unlock the next, listen in the songbook, background and resume, terminate and relaunch. Saves and settings survive. Playback stops appropriately and never overlaps. |
| Daily and replay | Check date rollover, replay and interrupted play offline. Preserve campaign unlocks and saved songs. Test invalid local data and a failed write without silent progress loss. |
| Performance | Measure frame timing, memory and battery during a 30-minute session with repeated transitions. Investigate crashes, ANRs, audio lag, overheating and sustained memory growth. |
| Updates | Install over the previous same-signer release when one exists. Confirm old saves and songs survive. Use Play-to-Play updates for distribution-signed installs. |

## 4. Publish accurate policies and complete the listing

- [ ] Review Dart and Android dependencies, native startup, merged release
  manifest, permissions, backup/transfer settings, storage, external links and
  observed network behavior. Require no advertising, consent, billing, login
  or analytics SDK in v1. Document the scope and limits of any traffic check.
  Keep local progress, daily state, songs and preferences on device. Verify
  deletion and restore behavior before describing it.
- [ ] Follow the [website instructions](../../../apps/website/AGENTS.md) for the
  planned `/games/pondchime` page, home card, `/support`, `/privacy` and `/terms`.
  Name Pondchime and MellowtockGames, date the policy, explain data flows,
  retention, security, deletion, contact and children’s treatment. Separate
  website hosting and voluntary support email from gameplay. Include direct
  in-game privacy and terms access and a useful offline summary.
- [ ] Build, check and preview the site on mobile and desktop. On a publication
  task, deploy **Hosting only** to `mellowtock`. Verify public HTTPS pages and
  game media against the output, preserving existing routes, verification tag,
  licenses and `app-ads.txt`. Confirm `https://mellowtock.web.app/privacy` covers
  this build and is public worldwide, read-only HTML and accessible without
  login. Follow [Google's privacy requirements](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en).
  Keep the Play button absent until public availability is checked.

Use the [listing draft](store/README.md) only after comparing every claim to the
release. [Play limits](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en)
are 30 characters for the name, 80 for the short description and 4,000 for
the full description. Check spelling and localize only for supported languages.
Provide release notes specific to the version.

| [Store media](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en) | Prepare and verify |
| --- | --- |
| Store icon | 512 × 512 RGBA PNG, at most 1,024 KB. Check legibility beside the separate Android launcher icon. |
| Feature graphic | 1,024 × 500 RGB PNG or JPEG. Keep the otter and loop readable near the center. Credit generated key art separately. |
| Phone screenshots | Play allows 2–8. Aim for 4–6 native captures, including at least three 1,080 × 1,920 portrait gameplay shots for recommendation formats. Use JPEG or RGB PNG without alpha, up to 8 MB each. Show the loop, a moth and flower puzzle, sailing and the songbook. |
| Other screens and video | Capture supported form factors directly. Optional short, embeddable public or unlisted YouTube preview with ads off and no age restriction. Show play in the first 10 seconds and use at least 80% actual gameplay. |

The [draft icon](store/icon.png) and [feature graphic](store/feature.png) matched
the required dimensions and PNG color types on 18 December 2026. The icon was
725,093 bytes. See the [art record](art/README.md) for provenance.
Record the device, version, scene, source file, rights and any edits. Provide
descriptive alt text up to 140 characters per image. Keep generated artwork,
browser previews and test fixtures out of native gameplay captures.

### Draft App content answers

Review [each current declaration](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)
against the audited bundle. These are anticipated answers for v1 only.

| Field | Draft and evidence required |
| --- | --- |
| Access and ads | All functionality available through ordinary play. No credentials, ads, paid unlocks or purchases. Check for promotional links and advertising identifiers. |
| Age and content | Ages 6 and up including families. Verify suitability for each selected band from 6–8 through 18+. Review [Families](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en), imagery, language and external destinations. Complete IARC for a puzzle game based on actual content, including interaction, purchases and chance mechanics. Record assigned ratings. |
| Data safety | Propose no collection or sharing only if the audit supports it. Complete [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) even for a zero-data release. The internal-only exception ends before closed, open or production distribution. |
| Remaining prompts | Resolve every applicable permissions, advertising ID, government, health, financial and country-specific declaration. Record exceptions and any required fixes. |

## 5. Distribute, verify and recover

1. [ ] Upload the verified AAB to [internal testing](https://support.google.com/googleplay/android-developer/answer/9859348?hl=en).
   Confirm version, certificates, supported devices and delivery. Inspect
   pre-launch results and exercise fresh Play installs with trusted testers.
   Resolve blockers, preserve prior builds and repeat on any replacement.
2. [ ] Conduct a closed playtest for first-loop clarity, comfort and voluntary
   return. Record feedback without identifying players. Verify actual Console
   eligibility. The [12 testers continuously opted in for 14 days](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
   rule covers personal accounts created after 13 November 2023. Check the
   restored account before applying that requirement.
3. [ ] With release authorization, promote the tested bundle from the library,
   review countries and notes, resolve Console errors and inspect Publishing
   overview before sending for review. [Percentage rollouts](https://support.google.com/googleplay/android-developer/answer/6346149?hl=en)
   apply to updates. A first launch reaches the selected production markets.
4. [ ] Record submission, review decision and availability separately. Confirm
   a public Install listing outside test tracks in intended markets, check
   publisher, privacy and website links, then verify a real Play installation
   and offline play. Only then add and verify the website's Play link.
5. [ ] Review Android vitals, reviews, support and available aggregate return
   data after 24 hours, 72 hours and a week. Investigate any reproducible crash,
   data loss, blocked play or child-safety concern immediately. Stop expansion
   and prepare a higher-code, save-compatible fix. The [full release halt](https://support.google.com/googleplay/android-developer/answer/16285429?hl=en)
   requires a previous eligible version on the track. Plan for a forward fix
   on first release. Preserve affected save fixtures without personal data.

For each candidate add a dated entry to [the work log](STATUS.md) with source
revision, package, version and code, hashes, public certificate fingerprints,
check outcomes, missing evidence, track, territories, decision and next step.
Keep private Console captures and credentials out of the repository. Use the
[future ad plan](ADS.md) for a separate update after the ad-free launch.
