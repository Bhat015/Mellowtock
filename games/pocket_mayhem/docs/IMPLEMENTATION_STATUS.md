# Pocket Mayhem — Implementation Status

Verified snapshot: 8 December 2026. This document separates the current playable from the larger product plan.

## Current state

There is a Flutter game with **24 authored biscuit-delivery puzzles**, local progress, movable/rotatable props, real physics simulation, immediate retries, and a warm illustrated interface. This is the first playable campaign. It is not the planned 144-puzzle commercial release.

The canonical current registry is [`lib/game/levels.dart`](../lib/game/levels.dart). The `W1-01`–`W6-24` briefs in [CONTENT_PLAN.md](CONTENT_PLAN.md) are future editorial goals. Their names, sequencing, mechanics, and identifiers do not describe the 24 runtime boards one-to-one.

### Build and smoke-test evidence

The final source baseline passes **153 Flutter tests (99 physics/content, 17 monetization, 37 UI/persistence)** and **5 Python release-configuration tests**. `flutter analyze` reports no issues. The 37-test subsection below describes its UI, gesture, and save coverage.

- Android debug build succeeded with JDK 17 through `tools/build_android.sh`, without changing globally configured Java 25.
- An optimized ARM64 APK of approximately 25 MB was separately signed with the Android development key and saved locally as `artifacts/pocket-mayhem-preview.apk`. Build artifacts are not included in Git. Production release configuration has no debug-signing fallback.
- The preview passed native smoke testing on the dedicated `PocketMayhem_API34` emulator: launch, actual tutorial delivery, next puzzle, wrong-arrangement failure, retry, and persisted progress. The emulator was stopped afterward.
- The optimized browser build passed smoke testing with zero JavaScript errors. Native and browser screenshots were inspected.
- Physical Android devices, an API 36 runtime, iOS builds/devices, and real billing/consent remain untested. Store publication and production monetization configuration remain release work.

The browser preview can be served locally from `build/web` at `http://127.0.0.1:8765`. See the [README](../README.md) for reproduction commands and [Architecture](ARCHITECTURE.md) for technical limits.

### Actual puzzle registry

| Runtime ID | Title | Runtime ID | Title |
| --- | --- | --- | --- |
| 1 | First bite | 13 | Over the cupboard |
| 2 | The other way | 14 | Shelf hopper |
| 3 | Under the shelf | 15 | Through the window |
| 4 | A gentle nudge | 16 | Return chute |
| 5 | Spring snack | 17 | Three-point bank |
| 6 | The switchback | 18 | Wind tunnel |
| 7 | Air mail | 19 | Double bounce |
| 8 | Easy does it | 20 | Backspin |
| 9 | Second helping | 21 | Low ceiling |
| 10 | Floating breakfast | 22 | The elbow |
| 11 | The long way round | 23 | Bowl on a shelf |
| 12 | Ridiculous delivery | 24 | The breakfast machine |

### Implemented behavior

| Area | Present in the playable | Important boundary |
| --- | --- | --- |
| Physics vocabulary | Ramps, springs, and fans, with authored sockets and discrete rotations. | Dominoes, gates, levers, and a separate bounce-pad mechanic remain planned. |
| Planning controls | Gadget selection, move between numbered spots, drag/tap interaction, rotate, undo, launch. | Automated QA covers buttons and real pointer gestures, including drop, swap, and cancellation. Touch accuracy on physical phones remains untested. |
| Attempts | Real simulation, success/failure, reset preserving arrangement, next puzzle, pause/resume. | The opening tutorial starts with a successful arrangement; later boards require changes. |
| Progress | Saved completion, best star count, best simulation time, sequential unlocks, draft arrangements. | Local to this installation; no account or cloud save. |
| Prototype medals | Completion, unassisted completion, and a simulation-time efficiency star. | These are not the planned authored Craft and alternate-route Remix objectives. |
| Hints | An authored solution supplies one placement/orientation suggestion at a time. | The proposed three-stage visual hint ladder is not yet implemented. |
| Daily mode | A date-based replay drawn from the installed campaign. | It is not a new authored remix each day; the separate 30-remix catalog remains planned. |
| Presentation | Generated workshop hero/icon assets, illustrated interactive board, mascot, effects, bundled fonts, sound cues. | Final material/lighting polish and six distinct campaign worlds remain production work. |
| Settings | Sound, haptics, reduced motion, Restore purchases entry point. | Native audio, vibration, and live store restoration are not proven by widget tests. |
| Board framing | Planning board width retained during simulation, board aligned consistently at the top. | Regression below verifies launch and result framing at the normal-phone test size. |
| Monetization boundary | Policy/controller, store-verification client, configuration gates, explicit restore path. | Ordinary development builds have ads and purchases disabled. A deployed verifier and real store acceptance tests remain required. |

See [MONETIZATION_AND_RELEASE.md](MONETIZATION_AND_RELEASE.md) for the current commercial policy, service contract, configuration, and external release gates. Its exact policy protects the first ten completions: the earliest eligible boundary is after completion eleven, provided every other time/frequency/consent condition is met.

## UI and persistence verification

The UI/persistence suite contains **37 passing tests** against the 24-level registry, including six pointer-gesture regressions. The final full-suite run also passed. To run this subset:

```sh
flutter test --no-pub test/ui test/services/game_store_test.dart --reporter expanded
```

Files: [`test/ui/game_flow_test.dart`](../test/ui/game_flow_test.dart), [`test/ui/drag_flow_test.dart`](../test/ui/drag_flow_test.dart), [`test/services/game_store_test.dart`](../test/services/game_store_test.dart).

### UI coverage

- Home → opening puzzle → actual physics win → next puzzle → back to workshop.
- 320 × 640 and 390 × 844 logical viewports, each at 1.0× and 1.5× text scale.
- Bundled DM Sans and Fredoka fonts loaded, so layout checks use shipped glyph metrics rather than Flutter's square test fallback.
- Default animated mode and reduced-motion paths.
- An actual failed second-puzzle attempt, immediate retry, rotation, undo, and successful corrected solution.
- Move and undo persisting an unfinished arrangement through back/return navigation.
- Real pointer drags on a three-gadget board at 320 × 640 and 390 × 844: an empty-socket drop commits and saves only on release; an occupied-socket drop swaps both gadgets while preserving valid placements; pointer cancellation clears the drag preview without changing or saving the arrangement.
- Pausing freezes an attempt; resuming finishes the same attempt.
- Board rectangle remains unchanged through launch and the successful result in the normal-phone regression.
- Settings stays usable and scrollable on the small viewport at 1.5× text scale.
- Every one of the 24 authored boards exposes a reachable launch control and rotate control on the small viewport at 1.5× text scale, with no reported layout exception.

The tests advance real simulation frames rather than replacing the physics with a fake win. They use bounded frame pumping because the game intentionally maintains an animation ticker.

### Persistence coverage

- New-player state and sequential unlocking.
- Completion restoration and clearing the completed puzzle's draft.
- Replays preserving higher earned stars and faster prior times.
- Daily completion not unlocking the campaign or erasing campaign drafts.
- Sound, haptics, and reduced-motion settings surviving store reconstruction.
- Multiple-prop drafts preserving exact placements without mutating authored level data.
- Malformed progress JSON falling back safely.
- A malformed individual progress record not discarding later valid records.
- Malformed draft JSON, missing or unknown gadgets, invalid sockets/rotations, wrong field types, short records, and duplicate occupied sockets falling back to the authored playable arrangement.

## What this verification does not establish

Widget tests run inside Flutter's test environment, not on a physical Android phone. Native audio channel creation/disposal is stubbed and sound is disabled in these tests. The monetization controller is not initialized, so this suite makes no ad-network or store calls and does not prove billing, consent UI, receipt validation, or purchase restoration.

The UI sweep checks controls for all 24 boards, and the gesture tests exercise one representative three-gadget board at both phone sizes. They do not solve every board through touch. Canonical-solution, failure, and frame-rate behavior have separate physics tests under [`test/game/`](../test/game/). The **37** count above refers to UI/persistence; the **153** total includes physics/content and monetization.

The preview evidence above does not certify a production-signed App Bundle, Play Console submission, store approval, physical-device performance, iOS deployment, or completed commercial configuration.

## Remaining product work

1. Playtest the current 24 puzzles with first-time players and measure understandable controls, real attempts, session length, and perceived fairness.
2. Reconcile the prototype sequence with the editorial campaign goals before producing further worlds.
3. Implement and teach dominoes, gates, levers, and any retained additional mechanics; author and individually validate the remaining campaign content.
4. Replace or extend prototype medals with meaningful authored mastery objectives if retained in the release design.
5. Build the curated daily remix catalog rather than claiming campaign replays are unique daily puzzles.
6. Complete the world art/audio pass and physical-device interaction, accessibility, offline, interruption, and performance QA.
7. Configure and deploy secure purchase verification, store products, real ad IDs/consent, privacy/support destinations, signing, and required store testing.
8. Validate the release artifact and complete store submission/review before reporting public deployment.

The planned **8–12 hour** experience is still unmeasured. The current 24-level prototype is not evidence that the full game's duration target has been achieved.
