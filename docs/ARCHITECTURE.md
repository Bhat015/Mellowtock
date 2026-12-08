# Pocket Mayhem — Architecture

Snapshot: 8 December 2026. The current game has 24 authored puzzles. Six worlds and 144 puzzles remain a production goal.

## Current implementation

Pocket Mayhem uses Flutter widgets, a custom-painted board, and a small pure-Dart physics kernel. It supports **ramps, springs, and fans**. It does not currently use Flame or Forge2D.

Flutter handles navigation, settings, controls, animation scheduling, and platform integration. Painting reads the same level and simulation data as the physics kernel. Local storage holds results and drafts. Commercial adapters stay disabled in ordinary builds.

The kernel is deliberately narrow: one moving circular biscuit interacting with static segments and bounded force regions. It is not a general rigid-body engine.

## Code map

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Preferences/services, app startup, asynchronous monetization initialization. |
| `lib/game/model.dart` | Coordinates, props, placements, levels, validation. |
| `lib/game/levels.dart` | Current 24 boards, initial layouts, canonical solutions. |
| `lib/game/simulation.dart` | Fixed-step motion, collisions, forces, goals, failures. |
| `lib/game/game.dart` | Exports and solution-based hints. |
| `lib/ui/home_screen.dart` | Continue, grid, daily entry, settings, purchase/restore controls. |
| `lib/ui/game_screen.dart` | Input, planning, ticker, pause/retry/results, save integration. |
| `lib/ui/contraption_painter.dart` | Scene, mechanisms, biscuit, bowl, mascot, effects. |
| `lib/ui/theme.dart` | Shared colors, fonts, panels, widget styling. |
| `lib/services/game_store.dart` | Progress, best results, settings, drafts, daily records. |
| `lib/services/sound_service.dart` | Platform audio feedback. |
| `lib/services/monetization/` | Ad policy, SDK lifecycle, store events, verifier client, configuration. |
| `tools/check_release_config.py` | Production configuration/native-artifact validation. |
| `tools/build_android.sh` | Debug Gradle build using local JDK 17. |
| `test/game/`, `test/monetization/`, `test/ui/`, `test/services/` | Separate behavioral verification. |

## Runtime flow

```mermaid
flowchart TD
    App[Flutter app] --> Store[GameStore / SharedPreferences]
    App --> Home[HomeScreen]
    Home --> Game[GameScreen]
    Levels[Authored level data] --> Game
    Game -->|placements| Sim[Simulation: 120 Hz]
    Sim -->|state and outcome| Painter[ContraptionPainter]
    Game -->|draft or win| Store
    Game -->|next-level boundary| Money[MonetizationController]
    Money --> Policy[AdPolicy]
    Money --> Native[Ads / consent / store]
    Money --> Client[HTTPS verifier client]
    Client -. service still required .-> Backend[Store-backed verification]
```

Planning owns placements. Edits update an authored socket/orientation arrangement and save it. Launch constructs a simulation; the ticker advances it and painting reads its state. Progress is recorded before an eligible next-level transition can involve advertising.

The painter does not award success. Monetization does not solve or unlock levels. Core game data does not import advertising or store SDKs.

## Physics and limits

- Board coordinates are 400 × 520 logical units; screen size affects rendering scale, not geometry.
- The biscuit is a circle. Solid props are line segments with collision thickness.
- The accumulator advances in **1/120-second steps**, at most 12 per `advance` call.
- Excess wall time is discarded. The screen also caps frame delta; background gaps do not skip attempts. Under frame loss, simulation can run slower than wall time, so real-device performance still needs measurement.
- Velocity is capped; two collision passes resolve segment corners.

| Mechanism | Actual model |
| --- | --- |
| Ramp | Static segment collision with low restitution. |
| Spring | Segment collision, greater restitution, bounded outward impulse, retrigger guard. |
| Fan | Directional acceleration inside a bounded forward region with distance falloff. |

The bowl has physical side/base segments. Success requires a downward crossing of its open top with clearance from the sides. Side entry, upward travel, and bounding-box overlap alone do not win. The planned settling interval is not implemented; resolve that design difference before final content production.

Leaving the board, becoming stuck, or reaching the simulation limit ends an attempt. There is one moving biscuit. Springs are not articulated assemblies; fan blades are visual.

Tests compare authored solutions across 30, 60, and 120 Hz rendering inputs. This does not promise bit-identical network replay across every architecture or future engine version. Changes to gravity, collisions, impulses, goals, or geometry require revalidating affected boards and canonical solutions.

## Engine decision before dominoes and levers

**Do not extend this circle/segment kernel into an improvised many-body engine.** Domino chains, pivoting levers, joints, moving gates, and contact constraints exceed its intended scope.

Before mass-authoring dependent levels, evaluate an SDK-compatible **stable Forge2D** release in isolation. Using Forge2D directly and adopting Flame's renderer are separate decisions. Current package metadata describes native Box2D bindings and a newer Dart requirement; choose based on actual compatibility. [Forge2D package](https://pub.dev/packages/forge2d).

The project uses Dart 3.11.1, while the current Forge2D package page lists 3.12+. Select a compatible stable version or make a deliberate SDK-upgrade decision. No engine package has been installed. Check native build assets, Android NDK/iOS toolchains, and web behavior. [Forge2D requirements](https://pub.dev/packages/forge2d).

The evaluation must demonstrate a stable domino chain, a pivoting lever with hard stops, a moving gate, and one existing ramp/spring/fan puzzle. Measure repeated solutions, frame pacing, interruption handling, package size, and Android/web/iOS builds. Define solver world units and rendering conversion; do not blindly copy the current coordinate scale.

If accepted, introduce a simulation boundary exposing stepping, visible body state, mechanism events, and outcome. Keep Flutter controls and commercial services outside it. Version and migrate level data and solutions explicitly. Avoid indefinitely maintaining two diverging rule sets in one campaign. If evaluation fails, resolve the engine problem or reduce scope before scaling content.

## UI and persistence

`GameScreen` owns/disposes its ticker, repaint clock, and sound service. Pause/interruption stops advancement. Flutter controls provide tap alternatives to dragging.

Six pointer-gesture regressions in [`test/ui/drag_flow_test.dart`](../test/ui/drag_flow_test.dart) cover a three-gadget board at 320 × 640 and 390 × 844. An empty-socket drop commits and saves on release, an occupied-socket drop swaps both gadgets, and pointer cancellation clears the preview without changing the arrangement or creating a draft. These are automated gesture checks; physical-phone touch accuracy remains a separate test.

The board retains its planning width while running and stays top-aligned. Shorter controls and result panels therefore do not enlarge or recenter it. A regression checks its exact rectangle before launch, while running, and after victory.

Reduced motion bypasses animated control resizing and suppresses decorative effects. Physical movement remains visible. Sound and haptics are separate. Layout tests load real fonts; physical touch accuracy and assistive-technology use remain separate checks.

`GameStore` uses SharedPreferences. `progress.v1` stores stars and best simulation times by numeric runtime ID. Drafts store gadget ID, socket, and orientation. Replays preserve better results; campaign wins clear their drafts. Daily replay neither unlocks campaign levels nor erases campaign drafts. Corrupt individual progress entries do not block later valid records; invalid drafts fall back to the authored layout.

There is no cloud save or account identity. Runtime IDs differ from the `W1-01` editorial briefs in [Content plan](CONTENT_PLAN.md). Add explicit content/physics versions and progress migrations before repurposing shipped IDs or changing solvers.

## Commercial boundary

Core play needs **no Firebase project or backend**. Ordinary builds disable advertising and purchases. SDK adapters activate only when platform/configuration gates allow them.

Production sales need a secure service that verifies actual store evidence and handles acknowledgement/revocation. The app contains an HTTPS client, not that deployed service. Uncertain ownership suppresses forced ads while preserving play. Remove Ads is a nonconsumable; Android-to-iOS ownership transfer is not promised.

See [Monetization and release](MONETIZATION_AND_RELEASE.md) for policy, restoration, verifier contracts, and real-store tests. Firebase/Cloud Run is a possible service-hosting choice, not a core gameplay requirement.

## Builds and evidence

- Android targets API 36, minSdk 24. The dedicated API 34 emulator passed launch, tutorial win, next, failure, retry, and saved progress using the development-signed optimized ARM64 preview.
- The approximately 25 MB preview was separately signed for installation. Production reads the owner's `android/key.properties`; absence leaves release unsigned, without debug-key fallback.
- The debug helper selects local JDK 17 without changing globally configured Java 25.
- Optimized browser smoke passed with zero JavaScript errors. Native and browser screenshots were inspected.
- Physical Android devices, an API 36 runtime, real billing/consent, and iOS remain untested. The iOS scaffold exists, but no successful iOS build is claimed.
- Configuration validation checks values/artifact consistency, not backend security or store approval.

Final source baseline: **153 Flutter tests (99 physics/content, 17 monetization, 37 UI/persistence) and 5 Python tests passed** on 8 December 2026. The UI/persistence total includes the six pointer-gesture tests. `flutter analyze` reports no issues.

| Change | Required evidence |
| --- | --- |
| Physics/level parameters | Canonical solutions, failure regressions, frame-rate consistency. |
| New board | Valid placements, actual solver success, fair failures, reachable controls, editorial review. |
| UI/navigation | Actual-font matrix, simulation flow, pause/retry, framing, drag/drop/swap/cancellation. |
| Save schema | Migration, corruption recovery, retained progress. |
| Ads/purchases | State/policy tests followed by native SDK/store acceptance. |
| Release configuration | Python gate, exact artifact inspection, signing, device QA. |
| Articulated mechanisms | Stable-engine evaluation before mass authoring. |

Passing these checks does not complete the 144-puzzle product, backend, or public store deployment.
