# Pocket Mayhem — Campaign and Content Plan

Status: original editorial direction, reconciled to the implemented runtime on 9 December 2026. A brief is not itself a level; the quality ledger records actual boards.
Companion specification: [Game design](GAME_DESIGN.md).

Implementation note: the runtime contains 144 campaign puzzles and 30 separate daily remixes. Numeric IDs 1–144 and 1001–1030 are authoritative. The original `W1-01`–`W6-24` briefs below preserve editorial intent rather than a one-to-one mapping. Contact circuits, shutters and belts replace articulated dominoes/levers. See [Implementation status](IMPLEMENTATION_STATUS.md) and the [actual quality ledger](../tools/content/QUALITY_LEDGER.md).

## 1. Scope and production rule

Planned launch campaign: **144 individually designed puzzles, arranged as six worlds of 24 levels**. Every level needs authored geometry, a deliberate player decision, at least one reliable solution, hints, and a completed validation record.

Production began with a **12-puzzle gate** and a **24-level first-world milestone**. The runtime has since expanded to the full **144-puzzle campaign and 30 separate daily remixes**, with explicit validated routes. The historical milestones and editorial briefs below do not map one-to-one to the implemented boards; use the quality ledger for the actual sequence and retained mechanisms.

The campaign is designed for short visits. A puzzle can take a minute to understand and complete; a harder one can take several attempts. Long-term value should come from a broad set of interesting machines and optional alternate objectives, not slow animations or withheld retries.

### Original scope accounting

The table records the original targets. Current optional coverage is 60 Craft and 51 Remix goals, alongside nine earned biscuit/trail styles; see the implementation status for the completed inventory.

| Content type | Planned quantity | Counts toward 144? | Completion requirement |
| --- | --- | --- | --- |
| Campaign puzzles | 6 × 24 = 144 | Yes | A distinct decision and validated geometry. |
| Craft objectives | Up to one per campaign puzzle | No | A valid, nontrivial efficiency condition. |
| Remix objectives | Up to one per campaign puzzle | No | A distinct optional route or constraint. |
| Curated daily catalog | Initial target 30 validated remixes | No | Explicit solution, objective, and date/catalog identity. |
| World finale animations | One per world | No | Result of a real solved puzzle, with reduced-motion treatment. |
| Cosmetics and workshop decorations | Milestone-driven, quantity to be set | No | Readable, nonfunctional, and rights-cleared. |

“Up to” is deliberate: an empty or trivial mastery objective is worse than an honest single accomplishment. The full launch target is rich mastery coverage, but only validated objectives appear in the shipped build.

## 2. Honest campaign-length hypothesis

**Eight to twelve hours is a hypothesis for engaged completion including retries and meaningful mastery, not a guaranteed duration for a first campaign pass.** It must be tested against actual timings.

The arithmetic for 144 ordinary completions is:

| Average active time per completed puzzle, including its retries | Total for 144 |
| --- | --- |
| 1 minute | 2.4 hours |
| 2 minutes | 4.8 hours |
| 3 minutes | 7.2 hours |
| 3 minutes 20 seconds | 8.0 hours |
| 5 minutes | 12.0 hours |

A five-minute average can conflict with the quick-play brief if it comes from frustration. Do not make puzzles slow merely to hit a duration claim.

A plausible model to investigate is a 3–6 hour first pass plus another 2–6 hours of voluntary mastery and daily content over later visits. This is a design hypothesis, not measured evidence. Players who ignore optional goals or solve quickly will finish sooner.

### What to measure

- Active planning time and simulation time separately.
- Attempts before first completion, excluding automatic test runs.
- Time spent idle or in menus, excluded from playtime claims.
- Percentage of players who choose mastery after their first win.
- First-time completion time distribution, not only an average.
- Whether a long puzzle creates a useful “I see it now” moment or an unexplained failure loop.
- Per-world completion and abandonment points.

Review the duration model after 12 levels, after 24 levels, and after at least one later world is tested. If the content cannot justify an 8–12 hour claim, change the claim or improve the content; do not conceal the gap with mandatory ads, grind, or waits.

## 3. Difficulty grammar

Difficulty increases through reasoning and combination, not tiny targets or unpredictable physics.

| Tier | Typical choices | Expected role |
| --- | --- | --- |
| Welcome | One editable piece; an obvious socket or orientation. | Learn the gesture and enjoy a first success. |
| Observe | Two plausible choices; outcome reveals the rule. | Learn to predict direction, force, or timing. |
| Combine | Two editable pieces; two known mechanisms interact. | Link causes across the machine. |
| Plan | Up to three pieces; order or route matters. | Think through a short sequence before launch. |
| Showcase | A visually rich machine with a small fair decision set. | Celebrate mastery without a sudden precision spike. |

Every six-level chapter should vary the shape of the question. A useful pattern is introduction, practice, contrast, combination, optional stretch, and payoff. This is not a rigid requirement to make every sixth level the hardest.

### Unacceptable difficulty

- A target that can be hit only by an almost invisible placement offset.
- Collision seams or inconsistent bounce values that determine success.
- A required mechanic that has not been shown or explained.
- A long forced replay of an unchanged opening sequence after every miss.
- A decoy that looks mandatory but has no understandable relationship to the machine.
- A sudden puzzle intended primarily to sell a hint, time extension, or skip.
- A random outcome that cannot be explained or reproduced through the same arrangement.

## 4. Original world progression briefs

This table preserves the initial themes and mechanism proposals. The implemented Toy Factory and Clockwork Loft use contact circuits, latched shutters and belts; articulated dominoes and levers are not part of the current campaign.

| World | Visual identity | Main new vocabulary | Player lesson | Finale idea |
| --- | --- | --- | --- | --- |
| 1. Attic Workshop | Honey wood, paper diagrams, teal tools, warm afternoon light. | Ramps, bounce pads, springs. | Direction, height, speed, and robust ricochets. | Ring a toy workshop bell through a short machine. |
| 2. Greenhouse | Glass panes, leaves, watering cans, soft green accents. | Fans and visible force regions. | Forces act over time and can combine with motion. | Deliver a seed biscuit to a tiny blooming planter. |
| 3. Toy Factory | Painted conveyors as scenery, blocks, rubber stamps, red accents. | Dominoes, switches, gates. | A route can depend on activating another part first. | Start a toy parade and open the final cup gate. |
| 4. Clockwork Loft | Brass, felt pads, pendulum shapes, midnight blue accents. | Levers and bounded weight transfer. | Use leverage and a reliable sequence of physical events. | Wind and ring a miniature clock scene. |
| 5. Rooftop Carnival | Paper flags, lanterns, toy booths, dusk coral accents. | New combinations of known mechanisms. | Choose a route and coordinate two short chains. | Light a compact carnival sign after the biscuit lands. |
| 6. Grand Contraption | A connected workshop showcase with restrained celebration. | Mastery of the complete vocabulary. | Read a larger machine while changing only a few pieces. | Complete the Pocket Mayhem machine and unveil the workshop. |

World scenery does not add hidden forces or collisions. The core prop appearance remains recognizable across themes. A fan in a greenhouse follows the same documented rule as a fan on the rooftop.

## 5. Proposed editorial opening: 12 puzzle briefs

These are concrete future briefs for authoring and revision, not the current runtime level list. Coordinates, physical values, and all success claims still require implementation and validation. Keep the machine small enough that a first-time player sees the whole cause-and-effect chain.

| ID | Working name | Editable pieces and decision | Fixed machine and intended solution idea | Teaching / validation focus |
| --- | --- | --- | --- | --- |
| W1-01 | The Missing Ramp | One ramp; choose its clearly marked socket. | Biscuit drops from a chute; ramp bridges the path into a wide cup. | Drag or tap-place, Go, success; no misleading alternative. |
| W1-02 | Other Way Around | One ramp; two orientations. | Same readable start, but the cup sits on the opposite side. | Rotation affects direction; both orientations have visibly different outcomes. |
| W1-03 | Mind the Gap | One ramp; two plausible sockets. | A short platform ends before the cup; the correct ramp position carries the biscuit across. | Position matters; invalid or ineffective position fails quickly and clearly. |
| W1-04 | Gentle Landing | One ramp; two slope options. | A near cup can be overshot; a gentler path catches it. | More speed is not always better; generous landing margin. |
| W1-05 | First Bounce | One bounce pad; two orientations. | A falling biscuit must turn toward a cup beside the shaft. | Surface direction predicts bounce; no edge-of-pad hit required. |
| W1-06 | Corner Pocket | One ramp and one bounce pad. | The ramp sends the biscuit into a pad that redirects it to a protected cup. | First two-piece chain; short simulation and obvious causal links. |
| W1-07 | Up We Go | One spring; two orientations. | Biscuit lands on a spring below a raised cup. | Contact-triggered impulse; visible compression before launch. |
| W1-08 | Too Much Bounce | One spring; two sockets. | A tall launch overshoots from one position; the lower route catches the cup. | Same spring power, different geometry; no hidden tuning. |
| W1-09 | Soft Catch | One spring and one ramp. | Spring clears an obstacle; ramp receives and guides the biscuit down. | Use a landing surface, not a tiny direct hit. |
| W1-10 | Around the Box | One ramp and one bounce pad. | A fixed wooden block blocks the direct path; a clear side route works. | Read obstacles and route around them. |
| W1-11 | One Piece Too Many | Two available props, only one needed. | A straightforward ramp route exists; an unnecessary bounce complicates it. | Optional efficiency and meaningful restraint; a clearly labeled Craft goal. |
| W1-12 | Ring the Bell | Up to three pieces from the known set. | A short ramp → bounce → spring sequence captures the biscuit and rings a bell. | First showcase; every segment robust, no unseen new rule. |

### First-playable exclusions

No fan, domino, gate, lever, economy, online leaderboard, daily schedule, or ad SDK is necessary to prove these 12 levels. A mechanism should enter the playable only when it actually works; unsupported props should not appear as if interactive.

The first 12 should already have completion persistence, pause/reset, readable sound controls, a simple next-level flow, and a small visual quality baseline. They should not be a bare physics sandbox with 12 level labels.

### First-playable hint examples

For W1-05, hint 1 highlights the bounce pad and the cup; hint 2 shows an arrow from the pad toward the cup; hint 3 previews the authored pad orientation. The hints should reveal progressively useful information without consuming a resource.

For W1-11, the first hint says that not every available piece is needed. It should not show a generic “use fewer props” message on levels where all props are required.

## 6. Proposed first-world editorial briefs: levels 13–24

The following briefs deepen the same vocabulary instead of introducing too many mechanisms immediately. Promote a brief to an implemented level only when its geometry and distinct decision survive review.

| ID | Working name | Distinct decision |
| --- | --- | --- |
| W1-13 | High Road | Choose the higher of two ramp entry points to preserve enough speed. |
| W1-14 | Low Road | Choose the lower path because the higher path overshoots a safe landing shelf. |
| W1-15 | Bank Shot | Aim one generous bounce around a visible obstacle. |
| W1-16 | Double Cushion | Use a ramp to make a fixed two-bounce section enter at the correct angle. |
| W1-17 | Springboard | Place a spring where the biscuit contacts its active face instead of its side. |
| W1-18 | Home Stretch | Reuse two familiar props to complete a longer fixed machine with a short ending. |
| W1-19 | Catch and Roll | Select a landing ramp that changes airborne motion into a controlled roll. |
| W1-20 | Over and Under | Choose a spring route above one barrier and a ramp route below another. |
| W1-21 | The Spare Shelf | Select which of two landing shelves feeds the final cup. |
| W1-22 | Small Adjustment | Solve through one meaningful orientation change, with a wide accepted outcome. |
| W1-23 | The Long Way Home | Discover a visibly longer but safer route; do not confuse shortest with best. |
| W1-24 | Workshop Wonder | Three editable pieces activate a charming, mostly fixed finale machine. |

W1-13 and W1-14 must have different reasoning and geometry, not merely inverted coordinates. If both feel like the same puzzle in testing, replace one. W1-22 is not permission for pixel hunting; the accepted angle is a discrete authored choice.

## 7. Remaining world briefs

These outlines reserve teaching beats and variety for all 120 later campaign levels. They are intentionally grouped into six-level chapters so content can be produced and reviewed in coherent batches. Each numbered item must later receive its own full level record.

### World 2 — Greenhouse, levels W2-01 to W2-24

| Chapter | Six planned level decisions |
| --- | --- |
| 1. Meet the breeze | 01: turn a fan toward the biscuit; 02: choose a fan socket whose field overlaps the path; 03: distinguish a push from a bounce; 04: use airflow to cross a gap; 05: stop pushing before overshooting; 06: finish a short fan-and-ramp planter machine. |
| 2. Time in the air | 07: enter a force region higher; 08: enter it lower; 09: extend useful airtime with a spring; 10: let a fixed wall shape the route; 11: select the fan that supports a landing; 12: combine one fan and one ramp for a gentle catch. |
| 3. Routes through leaves | 13: redirect a falling biscuit sideways; 14: pass below an inactive-looking but clearly fixed obstruction; 15: use airflow before a bounce; 16: use airflow after a bounce; 17: choose one of two visible force corridors; 18: complete a watering-can set piece with three edits. |
| 4. Greenhouse flourish | 19: solve using a fan without the optional spring; 20: choose a ramp orientation that enters airflow cleanly; 21: cross a two-stage fixed breeze path; 22: collect an optional token through a higher route; 23: solve a fair combined fan/bounce challenge; 24: deliver the seed biscuit and trigger the greenhouse bloom. |

Fans initially remain continuously active during simulation. Timed fan switches are deferred until gates and triggers have been taught. Never hide the boundary or direction of an active force region.

### World 3 — Toy Factory, levels W3-01 to W3-24

| Chapter | Six planned level decisions |
| --- | --- |
| 1. Tip the first toy | 01: place one domino to connect a visible gap; 02: rotate the starter into the incoming biscuit's path; 03: choose the correct branch of a domino fork; 04: launch a biscuit into a broad starter target; 05: leave a decoy branch unused; 06: finish a short stamp-and-catch machine. |
| 2. Open the route | 07: trigger a clearly linked gate switch; 08: choose an earlier trigger route; 09: route the biscuit through a now-open passage; 10: distinguish a decorative door from a real gate; 11: connect the missing domino before the gate; 12: combine a ramp and domino starter. |
| 3. Cause before effect | 13: open the gate before the biscuit reaches it; 14: use a longer fixed biscuit path to allow a visible chain to finish; 15: choose between two linked switches; 16: use a bounce to reach a trigger; 17: use a fan to deliver the biscuit through the opened route; 18: coordinate one trigger and one final catch. |
| 4. Toy parade | 19: open only the required gate; 20: select the stable domino chain entrance; 21: redirect the biscuit after it starts a chain; 22: optional token route behind a secondary gate; 23: solve a two-gate machine with three editable pieces; 24: start the toy parade and capture the biscuit. |

Domino sequences should be brief and stable. Gates require visible link indicators or matched symbols so the player can infer what the switch controls. Avoid hidden Boolean logic and color-only linkage.

### World 4 — Clockwork Loft, levels W4-01 to W4-24

| Chapter | Six planned level decisions |
| --- | --- |
| 1. A little leverage | 01: place a lever under a falling biscuit; 02: choose the arm that moves toward the goal; 03: route the biscuit onto a wide lever contact area; 04: use the lever's stop as a reliable endpoint; 05: choose the correct lever socket; 06: finish a short brass-bell machine. |
| 2. Weight and release | 07: use a fixed falling weight to open a route; 08: trigger the weight before approaching a gate; 09: select a ramp that reaches the lever at a safe speed; 10: choose a spring angle that lands on the active arm; 11: avoid an unnecessary weight trigger; 12: connect a lever and a domino chain. |
| 3. Two-part machines | 13: lever opens a gate while the biscuit takes a broad arc; 14: gate release feeds a spring; 15: bounce routes the biscuit away from the moving arm; 16: fan supports a post-lever landing; 17: choose which of two levers to activate; 18: complete a compact clockwork cascade. |
| 4. Set the clock | 19: solve with one optional mechanism unused; 20: choose a reliable delayed route instead of racing a moving gate; 21: use a lever to create a landing surface; 22: collect a token through an alternate lever sequence; 23: solve a three-edit combination; 24: activate and ring the loft clock. |

Levers use hard stops, broad targets, and clear endpoints. The campaign does not require fine balancing, counterweight arithmetic, or a biscuit perched in unstable equilibrium.

### World 5 — Rooftop Carnival, levels W5-01 to W5-24

| Chapter | Six planned level decisions |
| --- | --- |
| 1. Choose a booth | 01: select a ramp path versus a spring path; 02: redirect through a fan-assisted hoop; 03: use a domino starter before a bounce route; 04: avoid opening an unnecessary gate; 05: land on a lever after a gentle arc; 06: complete a compact ring-toss booth. |
| 2. Two useful changes | 07: place a fan and landing ramp; 08: orient a spring and a bounce pad; 09: position a starter and a lever; 10: choose a gate route and a safe final catch; 11: remove an unneeded helper; 12: complete a two-chain booth with only two edits. |
| 3. A trick worth watching | 13: produce a high arc with a wide landing; 14: pass through a moving route only after its fixed safe endpoint; 15: choose a route that visibly opens a distant gate; 16: send a biscuit across two bounded airflow areas; 17: redirect a biscuit after a chain trigger; 18: create a short, readable fireworks-toy payoff. |
| 4. Carnival lights | 19: solve a three-prop machine with one spare socket; 20: identify the important first interaction in a busy-looking but simple scene; 21: choose a safer route over a direct bounce; 22: alternate checkpoint route for mastery; 23: combine the full known vocabulary in a compact scene; 24: light the carnival sign. |

This world adds combination depth, not more mechanic types. Theatrical decoration must remain lower contrast than the solution-critical machine.

### World 6 — Grand Contraption, levels W6-01 to W6-24

| Chapter | Six planned level decisions |
| --- | --- |
| 1. Workshop revisited | 01: recognize the ramp principle in a new geometry; 02: recognize a fan timing-by-distance principle; 03: choose a correct domino branch; 04: use a lever to prepare a route; 05: combine spring and gate knowledge; 06: solve a compact review machine with two edits. |
| 2. Read the whole machine | 07: identify the first missing cause; 08: fix the final landing instead of the start; 09: select the route that supports an intermediate trigger; 10: leave a working section alone; 11: use two props to repair separate faults; 12: solve a longer fixed cascade with a short reset path. |
| 3. Clever, not precise | 13: choose an indirect stable solution; 14: use a fan to enter a wide lever target; 15: trigger a gate before a spring launch; 16: route around a tempting dead end; 17: complete a visually dense machine with only one actual change; 18: solve a three-piece combination with a visible cause-and-effect explanation. |
| 4. Pocket Mayhem | 19: select among three clearly distinct route plans; 20: optimize a known type through a new constraint; 21: optional alternate goal for expert mastery; 22: complete a short chain with every edit meaningful; 23: prepare the penultimate machine with generous success margins; 24: complete the Grand Contraption and unveil the finished workshop. |

The finale must be solvable with the same controls and limits as the rest of the game. It should not suddenly require more than three movable props, reflex input, or a new mechanic.

## 8. Mastery objective catalog

Mastery adds authored variations to completed puzzles. It does not multiply the advertised campaign count.

| Objective type | Example | Requirements |
| --- | --- | --- |
| Fewer props | Finish without the optional bounce pad. | At least one validated solution exists with the lower prop count. |
| Alternate checkpoint | Pass through a visible brass ring before the cup. | Changes the route or placement; not automatically on the normal path. |
| Specific route | Use the upper chute instead of the lower chute. | Both paths are readable and physically valid. |
| Minimal activation | Finish without triggering the spare fan switch. | Activation is tracked reliably and visible to the player. |
| Clean chain | Activate the needed domino branch without the side branch. | Does not require an unstable edge collision. |
| Alternate cup | Land in a second marked cup for the remix objective. | The objective is selected before launch; the active goal is unambiguous. |

Avoid “complete three times,” “watch an ad,” “play for ten minutes,” “log in tomorrow,” and arbitrary hidden score thresholds. Speed mastery is not a launch priority because the core promise is relaxed experimentation.

### Objective data requirements

Every objective has a stable identifier, visible description, exact predicate, a known solution arrangement, expected event trace where relevant, and an automated or repeatable manual check. If an update changes a level, existing earned mastery stays earned unless the progress was corrupt; do not silently take achievements away.

## 9. Curated daily remix plan

Initial target: **30 validated remixes**, produced after the first world and content tools are reliable. These can reuse known machine assets, but each remix must change a meaningful decision through an alternate target, blocked route, different allowed prop, or checkpoint.

### Suggested catalog mix

| Family | Target count | Example variation |
| --- | --- | --- |
| Ramp/bounce | 6 | Reach the alternate cup using a different bank angle. |
| Spring/landing | 5 | Place the landing ramp in a new authored socket. |
| Fan routes | 5 | Cross a marked ring before the normal goal. |
| Domino/gate | 5 | Trigger one gate while leaving another branch untouched. |
| Lever combinations | 4 | Use the opposite reliable lever endpoint. |
| Mixed showcases | 5 | Solve a compact three-edit remix with a known solution. |

Daily availability should respect mechanic knowledge. An early player can receive an introductory catalog entry or see a clear “finish the introduction first” message. Do not drop an untaught lever puzzle into the second session.

### Scheduling and repetition

- Use a deterministic date-to-entry mapping for the installed catalog version.
- Display the puzzle identity and objective; record completion locally.
- A catalog of 30 entries repeats after its designed rotation unless new authored content is shipped.
- Say “daily challenge,” not “a unique new puzzle forever.”
- Mark returning entries honestly when useful; repetition can support a personal-best comparison.
- A small archive or a selectable recent-challenges shelf prevents missed days from feeling like lost content.
- Local clock manipulation affects only which unranked puzzle is visible; it must not yield paid currency or competitive rewards.
- Remote scheduling is optional future infrastructure, not a prerequisite for the first launch.

The first daily build needs tests around time zones, midnight, daylight-saving changes where applicable, clock changes, offline opening, and application updates that replace a catalog.

## 10. Level authoring record

Every level should have a structured record alongside its runtime data. It may begin as a simple file rather than a custom editor.

```text
id: W1-05
content_version: 1
physics_version: <current validated version>
world: attic_workshop
visible_number: 5
title: First Bounce
learning_goal: A bounce pad redirects motion according to its face.
new_mechanics: [bounce_pad]
required_prior_knowledge: [drag_or_tap_place, rotate, launch, reset]
editable_props: <type, allowed sockets, allowed orientations>
fixed_geometry: <explicit shapes and materials>
biscuit_start: <position and launch behavior>
goal: <shape, capture zone, settling rule>
failure_regions: <explicit bounds/regions>
simulation_limit: <validated duration with margin>
canonical_solution: <prop/socket/orientation assignments>
alternate_solutions: <known accepted arrangements>
craft_objective: <predicate and solution, or absent>
remix_objective: <predicate and solution, or absent>
hint_1: <focus attention>
hint_2: <suggest a useful change>
hint_3: <show a known arrangement>
expected_events: <optional ordered mechanism activations>
visual_notes: <readability and decorative treatment>
audio_notes: <mechanism and completion cues>
test_record: <devices, repeats, outcomes, reviewer, date>
status: brief | authored | validated | playtested | polished | release_ready
```

The level identifier is stable even if its visible order changes. Runtime content should validate required fields and reject unsupported mechanisms explicitly instead of substituting a misleading default.

## 11. Content validation pipeline

### Stage 1 — Brief review

State the player's important decision in one sentence. Compare it with nearby puzzles. If the difference is only a skin, mirrored layout, or a longer wait, redesign it before implementation.

### Stage 2 — Graybox authoring

Build the fixed geometry, editable sockets, orientation set, and goal using plain readable shapes. Establish the intended solution without decorative effects. Check that the choice is understandable from the initial view.

### Stage 3 — Solution and failure validation

- Store at least one canonical working arrangement.
- Execute it repeatedly with the current physics configuration.
- Test every meaningful alternative for small search spaces, or a documented subset for larger ones.
- Record unintended solutions. Accept creative valid solutions unless they bypass a required lesson or break the scene.
- Confirm failures happen clearly and promptly, with immediate reset.
- Check margin: a solution should not depend on unstable contact, a single frame, or a microscopic gap.
- Validate goals and mastery against events and actual capture, not just proximity.

For deterministic simulation tests, repeated identical runs catch regressions but do not alone establish robustness. Also inspect contact margins and test representative device/frame-interruption conditions.

### Stage 4 — Teaching and pacing review

Give the puzzle to a first-time player when possible. Observe without explaining the answer. Record what they thought each part did, their first adjustment, their response to a miss, and whether they wanted to retry.

If a player solves by brute force without understanding, decide whether the level is a useful early experiment or an unclear later puzzle. If several people make the same wrong inference, change the visual language or geometry before writing more tutorial text.

### Stage 5 — Visual and sound polish

Apply the shared material kit, world decoration, animation, and audio. Re-run the physics and readability checks after polish. Decorative art must not create false collision expectations or hide sockets.

### Stage 6 — Release review

Check saved progress, hint correctness, objective text, safe areas, small screens, reduced motion, offline behavior, and time-to-reset. Mark the level release-ready only after its test record is complete.

## 12. Content definition of done

A level counts as finished only if all of the following are true:

- It has an explicit unique decision and fits its teaching position.
- It obeys the maximum of three editable props.
- Every socket, allowed orientation, and physical value is authored.
- At least one canonical solution is saved and reproducible.
- The player has useful visual evidence for that solution.
- The intended solution has a robust margin and has passed the required device checks.
- Failures are clear; reset is immediate and does not lose the arrangement.
- The goal capture matches the visual cup and cannot trigger accidentally.
- Hints correspond to the final level version.
- Every displayed mastery objective has a separate valid test case.
- The scene fits supported screen shapes with no obscured controls.
- Art, animation, sound, and haptics support the solution rather than hiding it.
- Completion and mastery persist through app restart.
- No placeholder label or unimplemented mechanic is exposed.
- A reviewer has accepted the level and recorded remaining nonblocking notes.

World completion also requires a sensible local difficulty curve, visible variety, a working finale, and a clear transition to the next world.

## 13. Original production checklist without calendar assumptions

This is the historical implementation sequence, not a list of outstanding coding tasks. The implemented content and mechanism substitutions are recorded above; current acceptance and store tasks are listed in [Implementation status](IMPLEMENTATION_STATUS.md).

1. Implement the smallest physical toy and confirm the coordinate/input model.
2. Author W1-01 to W1-03; validate snapping, orientation, goal capture, and reset.
3. Add bounce and spring behavior; author the rest of the first 12.
4. Add save flow, settings, basic hints, and a coherent warm workshop treatment.
5. Playtest the 12-level build and repair unclear rules before scaling content.
6. Author W1-13 to W1-24 and pilot meaningful Craft/Remix objectives.
7. Establish the level schema, canonical solution storage, and regression workflow.
8. Implement and teach fans; finish and review Greenhouse before adding the next mechanism family.
9. Implement dominoes/gates; finish and review Toy Factory.
10. Implement bounded levers; finish and review Clockwork Loft.
11. Build Rooftop Carnival and Grand Contraption using the proven mechanism set.
12. Complete mastery coverage, workshop rewards, and the curated daily catalog if retained in launch scope.
13. Revalidate the entire campaign with the final physics and art versions.
14. Complete monetization, purchase restoration, platform compliance, store assets, and physical-device release checks.
15. Submit through the appropriate store tracks and complete external release gates.

Do not treat steps 8–12 as bulk level generation. Each chapter follows the same authoring and validation process as the first world.

## 14. Content quality ledger

Maintain an inventory generated from actual level files, not this outline. Useful columns are:

| Field | Purpose |
| --- | --- |
| Level ID and content version | Stable identity and change tracking. |
| Brief / authored / validated / playtested / polished / release-ready | Distinguish planned from finished. |
| New lesson and important decision | Find repetition and missing teaching. |
| Canonical solution status | Expose unsolved or fragile content. |
| First-pass timing and attempts | Tune pacing with evidence. |
| Craft and Remix validation | Prevent empty mastery claims. |
| Device and physics version tested | Track regression obligations. |
| Open issue and severity | Prevent known blockers being forgotten. |

Implementation now contains **144 campaign puzzles plus 30 daily remixes**. The actual per-board record is in [the quality ledger](../tools/content/QUALITY_LEDGER.md); no duration or human-playtest claim follows from the count.

## 15. Release-content decisions to revisit with evidence

- Does each mechanism remain readable with the warm illustrated art style?
- Is three editable props enough to create satisfying later-world depth without overwhelming newcomers?
- Does the first world teach the rules with minimal text?
- Are daily remixes worth the additional authoring and QA before initial release?
- Does mastery produce new decisions, or would a smaller set of excellent alternate objectives be better?
- Can the full campaign support the proposed duration honestly?
- Do later chapters preserve the quick-open, short-session experience?
- Is every advertised feature present in the release build rather than merely described in the plan?

If a content target changes, update the store promise, level inventory, and plan together. Never fill a numerical gap with unreviewed variations and call them handcrafted puzzles.
