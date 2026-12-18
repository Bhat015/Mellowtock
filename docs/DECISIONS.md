# MellowtockGames — decisions and project history

Recorded through **18 December 2026**. This is the durable rationale/history
ledger. Use [PROJECT_HANDOFF.md](PROJECT_HANDOFF.md) for the current state and
the [release record](../games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md) for exact
candidate evidence. A proposal below is not proof it was deployed or accepted.

## Product and studio decisions

| Decision | Reason and consequence |
| --- | --- |
| Build Pocket Mayhem first | The owner wanted a marketable short-session game with depth beyond a trivial tap toy. The selected contraption puzzle concept supports visible cause/effect, experimentation and clips suitable for promotion. No market-success guarantee or measured retention is implied. |
| Android first, cross-platform source | Flutter/Dart supports the immediate Android target while retaining a path to iOS. An iOS scaffold is not an accepted native iOS release. |
| One studio monorepo | The owner intends to publish multiple games. Keep `Mellowtock` as the repo/folder, games under `games/`, studio applications under `apps/` and services under `services/`. No nested repositories or speculative shared engine package. |
| Exact brand: MellowtockGames | The owner selected Mellowtock Games / mellowtock.com originally; the spaced Play name was unavailable, so they explicitly chose **MellowtockGames**. Apply the current spelling publicly. Domain purchase/connection remains unconfirmed. |
| Individual India publisher | The owner has no incorporated company. Brand wording must not invent a legal company or replace the owner's legal identity in Google Payments. Approved public support is `ganeshbhat051@gmail.com`. |
| Authored replayable content | Implemented 144 campaign boards, 30 rotating daily boards and optional mastery/cosmetics instead of an endless procedural-content claim. Short sessions and repeated challenges are the goal; hours of human play are not measured by solution tests. |
| Offline core | No account, backend, energy limit or network dependency is needed to play and save locally. Hints and retries are free; losing network access must not block ordinary play. |
| Ages 6 and up, including children/families | Owner-confirmed intended audience. This guides reading complexity, advertising treatment, policy copy and Play declarations. Do not quietly change to an adults-only audience to simplify monetization. |

## Implementation choices

| Decision | Reason and consequence |
| --- | --- |
| Flutter painter + bounded Dart simulation | One biscuit, segments, forces and explicit contact circuits make the shipped puzzle set deterministic enough for meaningful route regression tests. Flame/Forge2D were not adopted. |
| Replace articulated-machine proposals | Bounce pads, belts, latched switches/shutters and linked fans fit the current model. Dominoes, pivoting levers, joints and many moving bodies need a deliberate engine evaluation; they are not secretly implemented by animation. |
| Preserve stable progress and puzzle identity | `progress.v2` migrates legacy v1 data. Campaign/daily IDs and canonical geometry must not be silently repurposed after submission. Physics changes require revalidation and an explicit migration decision when needed. |
| Actual gameplay media plus labeled key art | README/store/site previews should accurately show the game. Generated mascot/workshop art has separate provenance. Browser captures, native captures and fixtures must retain their labels. |
| Static website on Firebase Hosting | A profile/game/support/legal site needs no React runtime, server or database. Built-in Node tooling generates static pages with self-hosted media/fonts and no website analytics/accounts/forms. |
| Keep policy scope tied to the actual build | Initial generic drafts were refined to the ad-free release and website behavior. Bundled inactive SDKs require inspection; no-data app conclusions do not mean Hosting/support process no data. Future active ads/billing require new disclosures. |
| No repository-wide license chosen | A public GitHub repo is not an automatic open-source license. Preserve bundled font licenses/provenance; ask only if choosing a new legal license becomes part of the task. |

## Accounts, release and monetization

| Decision | Reason and consequence |
| --- | --- |
| Use the restored older Play account | The owner rediscovered their 2020/2021 account, submitted identity documents and received verification on 10 December. Subsequent account Policy status showed no account-level issues. The release route moved there; the earlier new-account closed-test guide is historical context. |
| Fresh app instead of transfer | The owner explicitly preferred a fresh package/build. `com.mellowtock.games.pocketmayhem` was selected and accepted in the production submission. Do not re-use the newer account's `com.mellowtock.pocketmayhem` draft or the early prototype `com.pocketmayhem.pocket_mayhem`. |
| Leave unrelated apps and the newer draft alone | The owner declined work on the two old apps and accepted their inactivity. Do not repair, delete, unpublish, transfer or close those resources just to clean up this project. |
| Ad-free first public release | Explicit owner change on 10 December. Build 5 has neither ads nor in-app purchases, and hides corresponding controls. This supersedes launch-with-monetization plans. AdMob, merchant and backend readiness are later-update work. |
| No banners | Preserve game space and avoid accidental taps. The implemented future policy uses occasional interstitials at explicit progression boundaries with strict initial/session/day spacing. No automatic interstitial on retry, failure, replay or daily play. |
| Conservative advertising for family audience | Neutral local age selection, unknown-age suppression, child-directed/G-rated requests for every implemented band and separate UMP under-age treatment for under-18 selections. An adult selection permits regional consent forms. A grown-up UI check does not establish legal consent or verified age. |
| Optional one-time Remove Ads later | Planned nonconsumable `pocket_mayhem_remove_ads`, backed by server-verified ownership and restoration. Earlier suggested prices are proposals, not confirmed product activation or store prices. |
| Pocket Mayhem billing tests | On 14 December the owner authorized deploying the purchase verifier on Blaze. The existing Play product and backward-compatible Buy option are active. Use the [deployment record](../services/purchase_verifier/DEPLOYMENT.md) for cloud and store acceptance status. The ad-free first release is independent. |
| Do not confuse In review with launch | The latest owner screenshot establishes production submission of 1.0.0+5 to 178 countries/regions. Approval, public listing and Play installation remain to be observed. Preserve the candidate; a needed next upload uses code 6+. |

## Tidy Tuck (second game)

| Decision | Reason and consequence |
| --- | --- |
| Build Tidy Tuck as the second game | Researched on 10 December 2026 and chosen by the owner: a real packing puzzle (exact-fit, solver-checked) dressed as everyday objects, between abstract block puzzles and shallow "tidy" ASMR apps. |
| All ages including children | Owner decision. Future ads must include appropriate mixed-audience age screening and child-directed treatment (11 December correction to the earlier no-age-screen plan); `AD_ID` and Privacy Sandbox permissions are removed. Purchases and support use a grown-up check; Privacy policy and Terms open directly. |
| Generated, solver-verified content | 160 boxes made by `tools/generate_campaign.dart` with a fixed seed, rated by an exact-cover solver and stored in `campaign.json`. Box ids are a save contract; never regenerate shipped boxes. Daily Tuck is generated on the device. |
| Own package and upload key | `com.mellowtock.games.tidytuck`; key `tidy-tuck-upload.jks`, separate from Pocket Mayhem's. |
| Ad-free 1.0, monetised 1.1 | Same route as Pocket Mayhem: AdMob app review needs a live listing, and Tidy Tuck needs its own verifier. Interstitials only after a new campaign box when tapping Next box, with the shared conservative pacing. |
| Rewarded hints off | Built and tested with sample ads, but Families policy requires opt-in/rewarded ads to be closeable after five seconds. Enable only after confirming a compliant AdMob format. |
| Purchase verification | Reuse `services/purchase_verifier` by making package/product configurable and deploying a second instance (see the Tidy Tuck monetisation plan §6.1). Not done yet. |

## Milestones with repository evidence

Commit links identify source milestones, not independent proof of every external
account action described in their accompanying documentation.

| Date | Milestone | Commit / evidence |
| --- | --- | --- |
| 8 Dec 2026 | First playable Pocket Mayhem and initial release plan. | [41f7971](https://github.com/Bhat015/Mellowtock/commit/41f7971) |
| 9 Dec 2026 | Selected studio brand and recorded India account setup. | [3c72ddf](https://github.com/Bhat015/Mellowtock/commit/3c72ddf) |
| 9 Dec 2026 | Organized the monorepo and added actual gameplay README media. | [be2aa8d](https://github.com/Bhat015/Mellowtock/commit/be2aa8d) |
| 9 Dec 2026 | Built and deployed the Firebase Hosting website with support, privacy, terms and verification. | [dcf05f9](https://github.com/Bhat015/Mellowtock/commit/dcf05f9), [website record](../apps/website/README.md) |
| 9 Dec 2026 | Recorded AdMob identifiers and published authorized seller file. | [232f824](https://github.com/Bhat015/Mellowtock/commit/232f824) |
| 9 Dec 2026 | Completed the campaign, daily/mastery content and Android release preparation. | [31ce087](https://github.com/Bhat015/Mellowtock/commit/31ce087) |
| 9 Dec 2026 | Prepared Play listing media/copy and original closed-testing submission pack. | [83ce337](https://github.com/Bhat015/Mellowtock/commit/83ce337) |
| 10 Dec 2026 | Hardened family controls, purchase recovery and Android acceptance. | [b6e0ea6](https://github.com/Bhat015/Mellowtock/commit/b6e0ea6) |
| 10 Dec 2026 | Prepared ad-free 1.0.0+5, fresh package for restored publisher account, current brand and matching policies. | [3065c6e](https://github.com/Bhat015/Mellowtock/commit/3065c6e) |
| 10 Dec 2026 | Owner submitted build 5 to Production; Console showed In review, 178 countries/regions, 0 installs and a temporary unreviewed name. | Owner-provided Console screenshot after the source milestone; private screenshot is not committed. |
| 10 Dec 2026 | Consolidated root and component handoffs and reconciled stale upload/setup instructions. | This documentation change; see [PROJECT_HANDOFF.md](PROJECT_HANDOFF.md). |
| 10 Dec 2026 | Built Tidy Tuck: engine, 160 boxes, art, audio, UI, family-safe monetisation code, signed ad-free 1.0.0+1, store assets, website page and documentation. Website deployed the same day with the owner's approval. | Tidy Tuck commits; [release record](../games/tidy_tuck/docs/RELEASE_ACCEPTANCE.md). |

## 11 December continuation

The owner requested the next Pocket Mayhem ads build while the ad-free release
remains in review, and a review of Claude's Tidy Tuck implementation. Preserve
both games' initial artifacts and stable content IDs. Prepare source fixes,
regressions and official-sample-ad acceptance independently of external setup.
Do not treat a sample ad or fake unit-test verifier as live commerce acceptance.

The new `monetization-test` mode combines Google's official sample ad units with
a real configured verifier and Play Billing so Remove Ads suppression can be
tested end to end. Sample ads do not make purchases free: use authorized Play
license testers and explicitly enabled test-purchase verification. Each different
bundle uploaded to Play needs a fresh version code.

The Tidy Tuck no-age-screen advertising plan was corrected after reviewing
[Google's full Families policy](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en).
The ad-free launch still has no age question; mixed-audience advertising is a
separate future implementation/review requirement. This does not change the
owner's intended all-ages audience.

## 18 December 2026 · Pondchime

The owner requested a distinctive, relaxing single-player game with reasons
to return, an ad-free first version and somewhat more frequent ads later.
[Research and design](../games/pondchime/docs/DESIGN.md) led to a musical
enclosure puzzle. The path is both the solution and the player's song.
Layered Flutter artwork keeps every insect and destination visible on a
small screen. A player can remix a tune or hear the whole collection.

Android first, offline local saves, proposed audience 6+ including families.
The proposed package is `com.mellowtock.games.pondchime`. Its debug build,
artwork and future store identity are separate from the other games.
The [later ad plan](../games/pondchime/docs/ADS.md) protects listening,
daily play and replays. The new proposal leaves both earlier games unchanged.
Actual milestones belong in the [dated log](../games/pondchime/docs/STATUS.md).

## How to add a decision

Record the date, owner requirement or concrete problem, selected behavior and
consequences for code/data/release operations. Link the implementing commit and
relevant evidence when available. Mark superseded proposals explicitly; do not
erase historical test records or turn pending work into completion claims.
Keep changing release status and exact artifact hashes in their dedicated records
rather than copying them into every planning document.
