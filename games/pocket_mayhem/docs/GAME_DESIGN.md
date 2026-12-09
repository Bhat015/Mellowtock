# Pocket Mayhem — Game Design

Status: product plan, not a statement of implemented functionality.
Owner: the project team (Ganesh + coding agent).
Last reconciled: 9 December 2026.
Companion specification: [Content plan](CONTENT_PLAN.md).

Implementation note: 144 campaign puzzles, six worlds, 60 Craft/51 Remix goals,
30 daily remixes and nine cosmetics are now implemented. The runtime replaces
articulated dominoes/levers with explicit contact circuits, latched shutters and
belts. The original editorial direction below is retained where useful; actual
inventory and release boundaries are in [Implementation status](IMPLEMENTATION_STATUS.md)
and the [quality ledger](../tools/content/QUALITY_LEDGER.md).

## 1. The game we are making

Pocket Mayhem is a portrait, single-player contraption puzzle game. A tiny toy machine is almost ready. The player moves or rotates up to three missing pieces, presses **Let it roll**, and watches a biscuit set off a satisfying chain reaction. A successful machine drops the biscuit into its goal and celebrates with a short, tactile payoff.

The intended experience is a complete puzzle in roughly one to three minutes, with immediate experimentation and no punishment for trying again. Players should be able to understand a clip without narration, open the game with one hand, and leave after a puzzle without losing progress.

Our distinguishing feature is the combination of **a readable little machine, a small meaningful intervention, and a theatrical chain reaction**. The interesting action is choosing how to change the machine. The animation then makes that choice delightful to watch.

The campaign target is **six themed worlds of 24 individually designed puzzles: 144 launch puzzles**. That inventory is now implemented and automatically validated. First-time-player feedback remains a release gate for difficulty, readability and enjoyment.

### Product promises

- A successful solution feels earned and can be reproduced.
- Failed attempts restart immediately; retries never trigger forced ads.
- The first interaction is play, not account creation or a reward calendar.
- Core campaign puzzles work offline after installation.
- Sound and vibration add pleasure but never contain required information.
- The player can see the important parts of the entire machine without panning.
- Progress survives closing the app; unfinished preparation is restored when practical.
- No stamina, replenishing lives, paid attempts, loss of streak rewards, or timed pressure to buy.

### Initial audience and positioning

Design for casual puzzle players who enjoy small physical experiments, visible cause and effect, and expressive toy-like visuals. Reading requirements should be low. The default experience is relaxed rather than reflex-driven.

Working store pitch: **“Fix a tiny machine. Press Let it roll. Enjoy the mayhem.”**

Working creative hook: a biscuit almost reaches its goal; one obvious gap remains; a finger adjusts a spring; the machine comes alive. The clip shows the actual controls and outcome available in the game.

The working title is not a completed store-name or trademark clearance.

## 2. Design pillars and practical tests

| Pillar | What it means in play | How we check it |
| --- | --- | --- |
| Small input, rich result | One to three editable pieces create a larger sequence. | A new player can point to the editable pieces before launching. |
| Understandable physics | Surfaces, arrows, moving parts, and feedback explain outcomes. | After a miss, the player can describe a plausible change to try. |
| Short but substantial | A puzzle has a few decisions, with optional mastery beyond a first win. | First-time sessions can end cleanly after one to three puzzles. |
| Tactile delight | Objects feel like crafted toys through shape, sound, and motion. | A successful run is satisfying even before score or collection rewards. |
| Respectful return visits | Interesting puzzles and visible progress invite return. | Core progress remains available without notifications, ads, daily attendance, or purchases. |

These are qualitative product tests. They are not claimed player research results.

## 3. Core play loop

1. **Inspect:** See the biscuit start, goal, fixed machine, and highlighted editable pieces.
2. **Adjust:** Drag an editable prop onto a valid socket, or rotate it between authored orientations.
3. **Predict:** Optional trajectory or direction indicators explain the first action without solving the entire puzzle.
4. **Launch:** Press Let it roll. Editing stops and the machine runs.
5. **Observe:** The camera stays stable; highlights show important activations without hiding the biscuit.
6. **Retry or finish:** A miss offers immediate Reset with the arrangement preserved. A win records completion before any optional next-step flow.
7. **Choose:** Continue, replay for mastery, return to the workshop map, or close the app.

### Planning and simulation states

| State | Allowed actions | Exit |
| --- | --- | --- |
| Planning | Move, rotate, undo, reset arrangement, inspect goal, hint, launch. | Let it roll starts simulation. |
| Simulating | Reset, pause, toggle sound; optional speed-up after it is proven readable. | Goal, clear failure condition, or manual reset. |
| Paused | Resume, restart, exit to map, accessibility settings. | Explicit selection. |
| Result | Continue, retry, mastery details, map. | Explicit selection; no countdown. |

Paused and background time never counts toward active-gameplay ad timers. On interruption, the application pauses rather than allowing an invisible result. If restoring a mid-simulation state is unreliable, resume at the preserved planning arrangement and explain it with a brief neutral message.

### Failures

Failure occurs when the biscuit enters a marked loss area, leaves the playable machine bounds, remains at rest outside the goal, or cannot complete within the authored simulation duration. The timeout exists to end stalled attempts, not to make the player race while planning.

Level authors must set a generous simulation limit that includes the slowest validated solution plus margin. A countdown is not shown during normal play. If the machine is still active near the limit, the player should be able to reset or finish observing rather than face a misleading instant loss.

The result uses gentle language such as “A little too far” or “Try the other angle” only when the game can infer the cause reliably. Otherwise use “Try again.” Do not invent diagnostic advice from a generic failure.

### Goal validation

A biscuit grazing the cup rim does not count. Success requires the correct biscuit to enter the goal's capture zone and remain captured for a short, configurable settling interval. Capture should be generous enough to avoid pixel-perfect outcomes and should match the visible cup shape.

The first version uses one biscuit and one goal. Multiple biscuits are out of scope until the main campaign design and performance justify them. A machine may trigger other objects, but the camera and goal remain legible.

## 4. Controls and constraint system

### Editable pieces

- At most three props are movable in a puzzle; many early levels use one.
- A visually distinct base, handle, or outline marks editable props. Color alone is insufficient.
- Fixed parts have no drag handles and never look accidentally interactive.
- Dragging reveals valid sockets and the prop's footprint before release.
- Invalid drops return to the previous valid position with a soft visual explanation.
- Rotation uses large tap targets and a small authored set of angles. Avoid free rotation in the first release.
- A tap-select, tap-destination alternative makes precise dragging optional.
- Undo changes the last placement or rotation in planning. It is always free.

### Authored sockets

Sockets intentionally restrict placement to positions that can be tested. Each level declares which prop types and orientations each socket accepts. An occupied socket is either unavailable or swaps compatible props through a clearly visible gesture; the first version should prefer the simpler unavailable behavior.

The system must not depend on the player guessing an invisible valid position. Every accepted orientation appears in the level data, and its collision geometry matches the preview.

Using three props must not turn into hundreds of arbitrary combinations. Authors should normally design a small search space that rewards observing cause and effect. A useful first-playable budget is one to three editable props, two to five meaningful sockets, and two to four meaningful orientations per prop. These are authoring guidelines, not a license to add busywork.

### Interface layout

- Top: back/pause, level identity, compact goal/mastery indicator.
- Center: the machine, framed to protect it from screen notches and system gestures.
- Bottom: context controls, undo, optional hint, prominent Let it roll/Reset.
- No ad banner takes space from the machine.
- Common controls retain their positions between planning and simulation where possible.
- A result sheet must not cover the satisfying final action before it finishes.

## 5. Mechanic vocabulary

Each mechanism needs a clear visual language, documented parameters, a reliable collision implementation, a small sound set, and at least one isolated teaching puzzle.

| Mechanism | Player understanding | Initial implementation constraint | Introduction |
| --- | --- | --- | --- |
| Ramp | Changes path and trades height for speed. | Fixed friction and slope choices; no tiny seams. | Attic Workshop |
| Bounce pad | Redirects a hit with a predictable bounce. | Consistent restitution and clear surface normal. | Attic Workshop |
| Spring launcher | Gives the biscuit a strong, directed push on contact. | Fixed power per visual spring type; authored direction. | Attic Workshop |
| Fan | Pushes the biscuit through a visible airflow region. | Bounded force field; visible on/off state. | Greenhouse |
| Domino | Carries a one-time chain reaction to a switch or release. | Stable bases, readable spacing, bounded chain length. | Toy Factory |
| Gate | Opens or closes a route after an explicit trigger. | Clear link to the trigger; no hidden logic. | Toy Factory |
| Lever | Converts a falling weight/contact into a change in the machine. | Robust pivot and stops; no precision-balancing requirement. | Clockwork Loft |

Later puzzles combine known rules. A reskin does not silently alter bounce, weight, friction, or force. If a variant behaves differently, its shape and tutorial must communicate the difference.

### Physics consistency

- Use a fixed simulation step and bounded catch-up work.
- Treat level coordinates as world units independent of screen size.
- Preserve simulation parameters in versioned level data.
- Avoid outcomes that depend on device refresh rate, visual effects, or touch sampling.
- Prevent tunneling for fast biscuits using suitable collision detection or speed limits.
- Keep required solutions away from fragile edges of success.
- Replaying the same valid arrangement should reliably produce the same completion on supported devices. Bit-for-bit cross-device replay is not a launch promise.
- If a physics update changes results, revalidate every affected level before shipping.

The first build may simplify mechanisms, but it must not present placeholder animation as a working physical interaction.

## 6. Campaign, progression, and mastery

The campaign has six worlds of 24 levels. Each world uses four six-level chapters. A chapter introduces, practices, combines, tests, and celebrates a compact set of decisions. The detailed sequence is in the content plan.

Progression opens the next level on completion. After a small opening set, a chapter may offer two or three available puzzles to reduce hard blocks. World unlock thresholds use ordinary completions, not perfect medals. The implemented threshold is 18 of the preceding world’s 24 completions; first-time playtesting can inform later tuning.

Players should always have a clear next level and a way to revisit prior levels. The map is a compact workshop shelf with readable numbers, not a long forced-scroll trail.

### Three separate accomplishments

1. **Solved:** Get the biscuit into the goal. This unlocks ordinary progress.
2. **Craft:** Meet an authored efficiency condition, such as using one fewer optional prop or activating only the necessary mechanisms.
3. **Remix:** Complete a distinct alternate objective that changes the route or decision, such as collecting a bonus token or passing through a second checkpoint.

Do not award an efficiency objective that is impossible given the required props. Mastery criteria are level-specific and visible before launch. No medal depends on watching an ad, making a purchase, completing a streak, or beating a hidden timer.

A proposed mastery objective is rejected if it is achieved automatically by the normal solution or merely asks the player to repeat the same arrangement several times. Not all first-playable levels need all three accomplishments; only validated objectives should appear in the UI.

### Rewards

Completion grants persistent campaign progress and a small workshop collection item or contribution. A simple launch collection can use authored milestone decorations rather than a complex currency store. Cosmetics do not change physics, boost success probability, or make the goal harder to read.

Avoid loot boxes, random duplicates, complicated exchange rates, and a daily stack of currencies. The player should be able to explain what they earned and why.

## 7. Returning to the game

Retention comes from interesting unsolved machines, mastery goals, visible workshop progress, and a modest daily challenge. It should work for someone who plays three minutes now and returns several days later.

### Curated daily remix

- A date selects one pre-authored, validated puzzle remix from a local schedule or approved catalog.
- The remix has a known solution and an explicit objective.
- It does not generate arbitrary random physics layouts.
- Each featured puzzle is playable without a network connection once its content is installed.
- A small archive allows missed puzzles to remain useful content; missing a day does not remove earned progress.
- An unranked local completion record can show personal results without a server.
- A global leaderboard is deferred because trusted scoring and cheating controls change the backend scope.
- Device-date changes may reveal another local challenge; they must not create financial benefits or affect core progression.

The implemented daily mode uses a separate 30-puzzle authored catalog and seven-day archive. The rotation repeats, and completion does not unlock campaign levels. See the content plan for the original catalog direction and the quality ledger for the actual boards.

### Return experience

Opening the app leads directly to Continue, with current world, next level, and optional daily challenge visible. Do not show several modal rewards, forced tutorials, or purchase prompts before play.

Notifications are out of the first playable. If added, they require an explicit opt-in after value is demonstrated and must never imply the player is losing progress by staying away.

## 8. Art direction

**Warm tactile workshop, presented in clean 2D layers.** The world looks assembled from painted wood, paper labels, brass hinges, felt, soft rubber, glass, and friendly plastic. Machines feel like small crafted dioramas with a touch of mischief.

### Visual hierarchy

1. The biscuit and current moving mechanism.
2. Editable pieces and their valid destinations.
3. Goal and important trigger relationships.
4. Decorative workshop scenery.

Background art remains quiet, low-contrast, and free of shapes that look like collision geometry. Playable surfaces have crisp silhouettes. Contact points stay visible, and shadows must not imply a false physical height.

### Palette and material language

- Base palette: warm cream, dark ink, honey wood, muted teal.
- Interaction accent: clear teal or blue with a repeated handle symbol.
- Goal accent: warm gold with a cup/flag symbol.
- Danger: a consistent striped shape and contrasting warning color.
- Each world adds an accent palette while preserving core interaction colors and symbols.
- Materials carry subtle texture at rest; avoid noisy textures on small props.

The final palette is validated on physical Android screens, in grayscale, and with common color-vision simulations. Exact hex values belong in the implemented theme after visual testing.

### Animation language

- A selected prop lifts slightly and casts a stronger shadow.
- Valid placement produces a restrained snap, short scale settle, and optional light haptic.
- Springs compress before releasing; fans visibly spin before their force applies; gates visibly move before a biscuit passes.
- Successful interactions produce tiny localized particles rather than a screen full of confetti.
- The cup celebrates with a small mechanical flourish and a clear completion badge.
- World finales may animate a larger toy scene after the actual goal capture.
- Decorative animation cannot move collision surfaces unless that movement is part of the physical mechanism.

Target 60 fps on representative mid-range Android devices. This is a performance goal to validate, not a statement about current builds. Reduced-motion mode removes screen shake, large bounces in UI, excessive particles, and unnecessary background motion while preserving all gameplay cues.

### Asset strategy

Use reusable prop silhouettes, material treatments, and animation components across all worlds. Each world earns its identity through a background vignette, accent props, music/ambient treatment, and a few special set pieces. Do not commission 144 separate detailed backgrounds.

AI-generated bitmap art may be useful for backgrounds or concept exploration, but collision-critical pieces need controlled dimensions, consistent perspective, clean transparency, and deliberate review. Every shipped asset needs a recorded source and usage rights.

## 9. Audio and haptics

The sound palette is soft clicks, wood taps, spring twangs, airy fans, small brass chimes, and short completion phrases. Layered musical notes can make a chain reaction sound intentional without requiring rhythm gameplay.

- Separate music, effects, and haptics controls.
- Avoid a sharp or punitive failure sound.
- Limit simultaneous sounds and vary repeated samples subtly.
- Use haptics for placement, a major trigger, and completion; never continuous vibration.
- Respect silent-mode/platform expectations and interruptions.
- The game remains fully understandable with all audio and haptics disabled.

## 10. Accessibility and device behavior

- Minimum practical touch targets of about 48 logical pixels, verified on small devices.
- Tap-select and tap-place alternatives to dragging.
- Large, legible labels; no essential text embedded in small decorative artwork.
- Color plus shape/icon for editable parts, goals, switches, and linked mechanisms.
- No required fast tapping, precise gesture speed, or accelerometer controls.
- Reduced-motion setting available from the first settings screen.
- Planning has no countdown. Replay and undo have no cost.
- Pause on interruptions; autosave successful completion immediately.
- Hints explain the intended action through visual and text cues.
- Avoid flashing effects; a short glow is preferable to rapid flashing.
- Preserve board proportions across supported aspect ratios and safe areas.
- Add meaningful semantics to menus and controls. Full screen-reader play of a visual physics board is a separate design problem; do not claim it without testing.

Initial orientation is portrait. Tablets may use a centered board with additional surrounding space, not stretched physics coordinates. Landscape support is deferred unless device testing reveals a specific need.

## 11. Monetization specification

The intended commercial model is free play with occasional interstitial ads after successful play, plus a **one-time Remove Ads purchase**. Price, regional price points, store product identifiers, provider, and consent integration are release decisions still to be completed.

### Interstitial eligibility

Every condition below must be true before requesting a forced interstitial:

1. Remove Ads is not owned and the entitlement state is reliable enough to serve ads safely.
2. The user has completed more than 10 distinct campaign levels lifetime; the first possible boundary is after the 11th new completion.
3. The user has accumulated at least 10 active gameplay minutes lifetime.
4. At least four new, distinct campaign levels have been completed since the last shown forced ad, or since first launch if none has shown.
5. At least five active gameplay minutes have passed since the last shown forced ad, or since first launch if none has shown.
6. Fewer than two forced ads have been shown in the current session.
7. Fewer than four forced ads have been shown during the preceding rolling 24 hours.
8. The app is at a natural post-completion transition, the player has chosen to continue, and the necessary consent/provider conditions permit an ad.

“Active gameplay” means time spent preparing or observing a puzzle while the application is foregrounded and the player is not idle. It excludes ads, loading, menus, purchase dialogs, background time, and result screens. The idle threshold is configurable and needs testing; do not let leaving a puzzle open satisfy timing limits.

A session continues across short interruptions and process restarts. Treat a gap of at least 30 minutes without active play as a new session for the cap. Persist session and rolling-window counters so restarting the app cannot increase ad frequency. If time moves backward or state is uncertain, suppress the ad conservatively.

The first-ten-level and first-ten-minute protections both apply. Passing one does not disable the other. Replaying completed levels and replaying a daily challenge do not count as new campaign completions for eligibility. A daily completion must not independently create an aggressive ad schedule.

### Ad placement behavior

- Never show forced ads on launch, during planning, mid-simulation, on failure, during retry, after a hint, while restoring purchases, or when returning from the background.
- Save progress before entering any ad flow.
- Show the completion payoff and result first. An eligible ad can occur only after the player selects Continue.
- No ad is required to unlock the earned next level.
- If an ad is unavailable, fails, or the app is offline, continue immediately.
- Do not block play while waiting for an ad to load. Do not show a late-loaded ad over a new puzzle.
- Increment counters only when the SDK confirms the ad was actually shown.
- When an ad closes or fails, restore a single predictable navigation path.
- Test interruptions, duplicate callbacks, rotation, app kill, and purchase state changes around the ad boundary.

These limits are the launch ceiling. Observed irritation or worse retention is a reason to reduce frequency. Higher revenue alone is not a reason to break the stated product promises.

### Remove Ads entitlement

- A nonconsumable, one-time purchase removes every forced ad, including any future forced placements in daily mode.
- It does not expire and is not presented as a subscription.
- A clearly labeled Restore Purchases action exists in Settings and the purchase screen.
- Ownership is restored through the platform's supported purchase mechanism and cached safely for offline use.
- Failed, canceled, pending, refunded, or revoked transactions are handled explicitly.
- The app must not claim success until the purchase flow confirms an entitlement.
- An already owned entitlement suppresses ad requests as well as ad display.
- Android and iOS purchase restoration follow their respective stores. Cross-store ownership is not promised without an account and entitlement service.
- Do not send an existing purchaser through a surprise rewarded-ad prompt as a replacement for removed interstitials.

### Hints and rewarded ads

The first release should supply a small free hint ladder: identify the relevant mechanism, suggest a direction, then show a known working arrangement after explicit confirmation. Use level-authored hints and avoid relying on a generic AI service.

**Rewarded hint ads are deferred.** If later adopted, they must be optional, clearly labeled, and paired with a free route to the underlying campaign content. They cannot be required to retry or solve. We should settle how they interact with Remove Ads before enabling them; the simplest initial product has none.

No consumable power-up economy or pay-to-skip difficulty is planned for launch.

## 12. Technical product boundaries

Android is the first release target. Maintain a cross-platform game architecture so iOS can follow after launch evidence supports it. The implementation team selects the engine and framework; this document specifies behavior rather than requiring a particular package version.

### Local-first content and progress

- Ship core level definitions and essential assets in the app.
- Store level completion, mastery, settings, current arrangement, and collection progress locally with a schema version.
- Migrations preserve earned progress when a level or physics version changes.
- Stable level identifiers are independent of visible numbering.
- Separate authored data, simulation, rendering, and platform services.
- No account or Firebase project is needed to prove the core game.
- Cloud saves, remote content, leaderboards, and live operations are separate later scope decisions.

### Analytics candidates

Collect only what is needed to improve the product and operate the chosen SDKs. Analytics and privacy choices are implementation/release work, not assumed complete.

Useful events include first launch, tutorial step, level start, attempt result, level complete, hint use, next-level choice, ad eligibility/show/failure, and purchase/restore outcome. Level events should carry stable level/content version and attempt duration so regressions can be traced.

Do not log personal text, contacts, precise location, or anything unrelated to the game. The campaign must remain functional when optional analytics is unavailable.

### Questions analytics should answer

- Can new players adjust a piece and launch without help?
- Which levels produce unexplained failure or repeated abandonment?
- Is a puzzle too easy, genuinely interesting, or merely slow to animate?
- Do players retry immediately after a miss?
- Do mastery and daily challenges create voluntary return visits?
- How often do users quit immediately after an ad?
- Does Remove Ads restoration behave reliably?

Small samples produce directional evidence. Do not declare a commercial success or failure from a handful of installs.

## 13. Production milestones and acceptance gates

These are sequential deliverables, not calendar weeks. Development may proceed continuously, but an unpassed gate remains unresolved work.

| Milestone | Deliverable | Acceptance gate |
| --- | --- | --- |
| A. Core toy | One biscuit, goal, one editable prop, snapping, launch, reset. | A valid arrangement succeeds repeatedly; controls are understandable on a physical phone. |
| B. Twelve-puzzle first playable | Real levels, teaching sequence, basic progress, visual baseline. | Every level has a tested solution, fair failure, readable result, and no placeholder claims of content. |
| C. Complete first world | 24 distinct puzzles, mastery pilot, settings, audio/haptics, save recovery. | First-time playtests show understandable controls and a workable difficulty curve; no unsolved physics defects. |
| D. Production pipeline | Validated level schema, authoring previews, solution records, regression runner. | A new level can be authored and validated without changing application logic; existing levels survive engine changes. |
| E. Remaining campaign | Five additional worlds, 120 additional levels, final art/audio variants. | All 144 levels individually pass the content definition of done; first-world quality is preserved. |
| F. Return systems | Mastery completion, workshop collection, curated daily catalog. | Objectives are distinct and attainable; local schedule and archive work offline; no fake endless-content claim. |
| G. Commercial and release build | Ads, Remove Ads, restore, privacy, store assets, signing, build. | Purchase and ad scenarios pass on test tracks; no interruption loses progress; requirements are checked against current store guidance. |
| H. Release and observe | Approved production rollout and crash/performance monitoring. | Real-device release candidate passes; store account requirements and external review are complete; critical issues have a rollback or fix path. |

An installable prototype and public store availability are different milestones. Store account verification, required testing, payment setup, and review can introduce external waiting time even when development proceeds without a weekly schedule.

### First-playable success checks

- At least five first-time testers, when available, try the opening puzzles without the developer explaining each step.
- Record observed confusion and attempt outcomes; do not treat five people as a retention study.
- Each early puzzle has a known solution and multiple repeated successful executions.
- On supported screens, every required piece, goal, and control remains visible and reachable.
- App interruption and restart preserve completed levels and settings.
- Visual effect density never obscures why the biscuit missed.
- Testers can stop after a puzzle and find Continue on return.
- No ads or monetization SDK are necessary for this first gate.

## 14. Definition of done

The launch game is done when the agreed launch scope exists and passes these checks, not when the menu lists its future features:

- All shipped campaign levels are real, distinct, solvable, and individually reviewed.
- Controls, simulation, goal detection, resets, hints, mastery, and saves behave as specified.
- Art and audio are coherent, licensed, legible, and free of placeholder artifacts.
- Representative physical Android devices meet the chosen performance and stability budget.
- Offline play, pause/resume, safe areas, audio settings, reduced motion, and purchase restoration are checked.
- Ads respect every eligibility rule and never appear on retries or for entitled users.
- Store metadata and screenshots show the actual product; content rating and data disclosures match the build.
- Release signing, backups, crash reporting, and a documented support route are ready.
- There are no unresolved critical or high-severity defects in the release candidate.
- External store checks and review are complete before public availability is reported as complete.

## 15. Main risks and decisions still open

| Risk or decision | Current approach | Evidence needed |
| --- | --- | --- |
| Physics feels arbitrary | Snap positions, authored orientations, robust success margins. | Repeated solutions across devices; first-time explanations of misses. |
| 144 levels become repetitive | Mechanic progression, distinct solution decisions, explicit rejection criteria. | Content reviews and playtest notes per chapter. |
| Full campaign takes far less than hoped | Measure active time, attempts, and mastery participation. | See the honest duration model in the content plan. |
| Visual ambition slows production | Shared prop kit and six focused world identities. | First-world asset production effort and device performance. |
| Ad frequency damages enjoyment | Strict caps, post-success placement, no retry ads. | Session exits and direct player feedback. |
| Daily mode becomes a maintenance burden | Curated catalog, explicit repetition policy, local schedule. | A finished catalog with validated remixes before enabling. |
| Purchases require more infrastructure | Keep one nonconsumable; defer cross-store accounts. | Supported purchase SDK and current store tests. |
| Public launch cannot happen immediately | Separate build readiness from account/testing/review gates. | Actual Play Console account and release requirements. |

The current software implements the campaign, return systems and commerce boundary. Remaining external release work is listed in IMPLEMENTATION_STATUS.md; no local build establishes store approval or commercial readiness.
