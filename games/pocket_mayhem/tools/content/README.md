# Pocket Mayhem content authoring

The shipping registry contains **144 campaign puzzles** (six worlds of 24) and **30 separate daily remixes**. These are explicit offline records, not random runtime boards. A title or a different decoration does not count as a new puzzle: each new brief states a route decision, has a real winning arrangement, and starts with a failing arrangement. Daily boards change a validated delivery problem and require a different arrangement; they repeat on a documented 30-board rotation rather than claiming endless generated content.

## Intentional physics scope

The engine remains a bounded, deterministic single-biscuit simulation. It supports ramps, loaded springs, directional fan fields, passive bounce pads, contact-driven belts, and latched shutters. Visible contact switches can retract a shutter or turn on a linked fan, optionally after a simulation-time delay. Required delivery rings and optional bonus rings use swept-circle contact detection.

This replaces the early design's physical domino chains and articulated levers. Those would need a tested rigid-body system and a different authoring process. The shipped circuits have explicit rules and observable causes; they do not imitate many-body motion with an animation or a hidden success flag. All successful deliveries require a descending entry through the bowl's open top with biscuit clearance.

## Public API

`lib/game/game.dart` exports the following:

- `levels`: immutable campaign registry, stable IDs 1–144. `worldIndex` is `(id - 1) ~/ 24`. IDs 1–24 preserve their original geometry, gadget angles, starting arrangements, and canonical solutions; new metadata and optional goals do not change their delivery physics.
- `dailyLevels`: independent immutable IDs 1001–1030. The store selects one using its UTC day key and keeps daily completion separate from campaign completion.
- `GameLevel`: source/velocity, goal bounds, fixed parts, editable gadgets, snap sockets, initial placements, canonical solution, switches, checkpoints, required checkpoint IDs, authored decision/hints, and nullable `craftGoal`/`remixGoal`.
- `Simulation(level, placements)`: `advance(seconds)` consumes bounded fixed 1/120-second steps. It exposes real position/velocity, status, elapsed time, impacts, touched part IDs, triggered switch IDs, and collected checkpoint IDs.
- `Simulation.isPartActive(part)` and `switchProgress(id)`: the painter can display the same gate/fan state and delay as the solver. A gate is active while closed; a linked fan is active after its switch delay.
- `Simulation.meets(goal)`: evaluates delivery plus the goal's actual ring/contact conditions. Saved solution arrays are validation data, never success conditions.
- `nextHint(level, current)`: identifies one differing canonical placement without mutating the player's layout.

Craft asks for a lighter machine that avoids a named helper. Remix asks for a different path through a bonus ring. Objectives are included only when an alternate arrangement really achieves them and the ordinary solution does not. When a board contains both, their authored arrangements do not grant the other objective. There are 60 Craft and 51 Remix objectives; not every board has three awards. Completion is independent of timing and legacy prototype stars.

## Authoring and compilation

Run these commands from the game directory with the existing Flutter/Dart SDK:

```sh
dart run tools/content/author_campaign.dart greenhouse
dart run tools/content/author_campaign.dart factory
dart run tools/content/author_campaign.dart clockwork
dart run tools/content/author_campaign.dart carnival
dart run tools/content/author_campaign.dart grand
dart run tools/content/author_daily.dart
dart run tools/content/author_daily.dart --verify
dart run tools/content/finalize_campaign.dart
dart format lib/game/levels.dart lib/game/generated_content.dart
flutter test test/game
dart analyze lib/game test/game tools/content
```

`author_campaign.dart` holds 120 individually written briefs. It searches each brief's small discrete control space and uses the real simulation to select a route. If a brief fails, bounded source/goal refinement can repair that same brief; it cannot increase the puzzle count. Accepted complete records are written to the five `*.candidates.json` files. The workshop's exact original records are retained in `legacy_levels.dart`.

`author_daily.dart` chooses distinct alternate delivery challenges from real routes, moves the goal by at least 65 logical pixels, rejects the old campaign solution, and checks bowl clearance. Its 30 accepted records live in `daily.candidates.json`.

`finalize_campaign.dart` discovers and validates optional alternate-route objectives, then compiles the explicit records into `generated_content.dart` and the per-board `QUALITY_LEDGER.md`. It never invents missing boards to reach a target count. `--campaign-only` writes `campaign.mastery.json` without replacing the registry; `--reuse-mastery` compiles that saved intermediate instead of repeating objective discovery. Use the latter only when the campaign candidate geometry is unchanged.

## Validation and limits

The game regression suite checks all 174 canonical deliveries, failing starting setups except tutorial 1, identical outcomes/events at 30/60/120 Hz, each advanced helper's causal contribution, each circuit's closed-switch failure, and all optional objective routes. New canonical routes and every optional objective tolerate source movement of ±1.5 logical pixels on each axis. Daily authoring additionally checks all nine combinations of those offsets.

Every new campaign/daily board fails if all editable helpers are removed. The preserved original level 16 can deliver using only its fixed chute when **all** helpers are removed; deleting helpers is not a player control, and its failing starting setup and each single-helper ablation remain verified. This compatibility exception is explicit rather than hidden by changing a saved board.

There are 62 campaign boards with circuits, including 20 with delayed relays and five with independent paired switches; 36 require delivery rings. The campaign uses one helper on nine teaching boards, two on 101 boards, and three on 34 boards. The daily catalog has five one-helper, fifteen two-helper, and ten three-helper boards.

The ledger records automated authoring validation, not completed human playtesting. Difficulty, readability on physical devices, enjoyment, and replay value still need observation with people. The kernel has bounded forces and step catch-up; it does not promise general rigid-body physics or physically realistic articulated contraptions.

A final numeric review found no exact source-relative translated or mirrored canonical arrangements among campaign IDs 25–144, and all switch/checkpoint circles stay on the board. It also identified two lower wall ends crossing bowl rims (53 and 88); these were shortened without changing their existing canonical or mastery solutions, then the complete regression suite passed again. Numeric checks supplement rendered/device review; they do not establish that every puzzle has a unique human strategy.
