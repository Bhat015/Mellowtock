# Pocket Mayhem — Architecture

Architecture reconciled 10 December 2026. The game contains 144 campaign puzzles,
30 separate daily remixes and validated optional mastery. The ad-free +5 Android
release is in production review. See [Implementation status](IMPLEMENTATION_STATUS.md)
for current evidence and [release acceptance](RELEASE_ACCEPTANCE.md) for the
canonical artifact record; local tests and accepted upload are not public approval.

## Current implementation

Pocket Mayhem uses Flutter widgets, a custom-painted board, and a small pure-Dart physics kernel. It supports **ramps, springs, fans, bounce pads, conveyor belts and explicit contact circuits**. It does not currently use Flame or Forge2D.

Flutter handles navigation, settings, controls, animation scheduling, and platform integration. Painting reads the same level and simulation data as the physics kernel. Local storage holds results and drafts. Commercial adapters stay disabled in ordinary builds.

The kernel is deliberately narrow: one moving circular biscuit interacting with static segments and bounded force regions. It is not a general rigid-body engine.

## Code map

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Preferences/services, app startup, asynchronous monetization initialization. |
| `lib/game/model.dart` | Coordinates, props, placements, levels, validation. |
| `lib/game/levels.dart` | Registry for 144 campaign and 30 daily boards, combining preserved workshop records and explicit compiled content. |
| `lib/game/simulation.dart` | Fixed-step motion, collisions, forces, goals, failures. |
| `lib/game/game.dart` | Exports and solution-based hints. |
| `lib/ui/home_screen.dart` | Continue, worlds/daily entry, settings and gated future purchase/restore controls; monetization/age controls are hidden in ad-free mode. |
| `lib/ui/game_screen.dart` | Input, planning, ticker, pause/retry/results, save integration. |
| `lib/ui/contraption_painter.dart` | Scene, mechanisms, biscuit, bowl, mascot, effects. |
| `lib/ui/theme.dart` | Shared colors, fonts, panels, widget styling. |
| `lib/services/game_store.dart`, `game_progress.dart` | Versioned progress/mastery, world unlocks, drafts, daily archive/history, cosmetics, settings and failed-save recovery. |
| `lib/services/sound_service.dart` | Independent effects/music playback and lifecycle control. |
| `lib/services/monetization/` | Ad policy, SDK lifecycle, store events, verifier client, configuration. |
| `tools/check_release_config.py` | Configuration/native-artifact validation for ad-free, preview, ad-test, billing-test and future monetized production modes. |
| `tools/build_android.sh`, `build_release.sh` | Debug and privately signed release builds using local JDK 17. |
| `../../services/purchase_verifier/` | Locally implemented Firebase Functions/Firestore service for Android purchase verification, acknowledgement and refunds. |
| `tools/content/` | Authored candidates, compiler, validation and per-board quality ledger; preserve stable IDs and legacy solutions. |
| `tools/android_smoke.py`, `tools/browser/` | Native emulator and actual browser-control checks/captures, with per-build evidence directories. |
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
    Client -. deployment pending .-> Backend[Implemented Android verification service]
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
| Bounce pad | Segment collision with bounded restitution. |
| Conveyor belt | Bounded tangential contact velocity along a marked direction. |
| Contact circuit / shutter | Swept sensor contact latches a trigger; its explicit delay controls a shutter collider or linked fan. |

The bowl has physical side/base segments. Success requires a downward crossing of its open top with clearance from the sides. Side entry, upward travel, and bounding-box overlap alone do not win. The implemented design captures on this valid top entry; the earlier settling-interval proposal was deliberately dropped.

Leaving the board, becoming stuck, or reaching the simulation limit ends an attempt. There is one moving biscuit. Springs are not articulated assemblies; fan blades are visual.

Tests compare authored solutions across 30, 60, and 120 Hz rendering inputs. This does not promise bit-identical network replay across every architecture or future engine version. Changes to gravity, collisions, impulses, goals, or geometry require revalidating affected boards and canonical solutions.

## Implemented scope decision

The expansion retains the one-biscuit kernel. Bounce pads use bounded restitution;
belts apply bounded tangential contact velocity; contact sensors latch and expose
real delay progress. A linked shutter is a discrete enabled/disabled collider,
while linked fans start after the same explicit delay. No joint, articulated
lever, domino chain or many-body dynamics is represented by decorative animation.
This replaces those parts of the original proposal and avoids a second physics
engine. Canonical and optional routes use the same kernel as the app.

## Future engine gate for articulated machinery

**Do not extend this circle/segment kernel into an improvised many-body engine.** Domino chains, pivoting levers, joints, moving gates, and contact constraints exceed its intended scope.

Before mass-authoring dependent levels, evaluate an SDK-compatible **stable Forge2D** release in isolation. Using Forge2D directly and adopting Flame's renderer are separate decisions. Current package metadata describes native Box2D bindings and a newer Dart requirement; choose based on actual compatibility. [Forge2D package](https://pub.dev/packages/forge2d).

The project uses Dart 3.11.1, while the current Forge2D package page lists 3.12+. Select a compatible stable version or make a deliberate SDK-upgrade decision. No engine package has been installed. Check native build assets, Android NDK/iOS toolchains, and web behavior. [Forge2D requirements](https://pub.dev/packages/forge2d).

The evaluation must demonstrate a stable domino chain, a pivoting lever with hard stops, a moving gate, and one existing ramp/spring/fan puzzle. Measure repeated solutions, frame pacing, interruption handling, package size, and Android/web/iOS builds. Define solver world units and rendering conversion; do not blindly copy the current coordinate scale.

If accepted, introduce a simulation boundary exposing stepping, visible body state, mechanism events, and outcome. Keep Flutter controls and commercial services outside it. Version and migrate level data and solutions explicitly. Avoid indefinitely maintaining two diverging rule sets in one campaign. If evaluation fails, resolve the engine problem or reduce scope before scaling content.

## UI and persistence

`GameScreen` owns/disposes its ticker, repaint clock, and sound service. Pause/interruption stops advancement. Flutter controls provide tap alternatives to dragging.

Six pointer-gesture regressions in [`test/ui/drag_flow_test.dart`](../test/ui/drag_flow_test.dart) cover a three-gadget board at 320 × 640 and 390 × 844. An empty-socket drop commits and saves on release, an occupied-socket drop swaps both gadgets, and pointer cancellation clears the preview without changing the arrangement or creating a draft. These are automated gesture checks; physical-phone touch accuracy remains a separate test.

The board retains its planning width while running and stays top-aligned. Shorter controls and result panels therefore do not enlarge or recenter it. A regression checks its exact rectangle before launch, while running, and after victory.

Reduced motion bypasses animated control resizing and suppresses decorative effects. Physical movement remains visible. Music, effects and haptics have independent settings. Layout tests load real fonts; physical touch accuracy and assistive-technology use remain separate checks.

`GameStore` uses SharedPreferences. `progress.v2` stores completion, independent Craft/Remix achievements, legacy stars and best simulation times by stable numeric ID. It merges valid `progress.v1` records and retains a compatible v1 copy; old timing stars do not become authored mastery. Drafts keep the existing gadget/socket/orientation format. Replays preserve earned objectives and better results; campaign wins clear their own drafts. Corrupt records are isolated and invalid drafts fall back to the authored layout.

Daily completion is stored separately by UTC date and puzzle ID, preserving the selected day across midnight and retaining history when the catalog changes. It neither unlocks campaign levels nor erases campaign drafts. Cosmetics, their selected tint/trail, and independent audio/accessibility settings also persist locally. Writes are serialized; storage failures remain visible and queued for retry rather than producing an unhandled asynchronous error. Closing the app before a failed save recovers can still lose the unsaved changes.

There is no cloud save or account identity. Runtime IDs differ from the `W1-01` editorial briefs in [Content plan](CONTENT_PLAN.md). Add explicit content/physics versions and progress migrations before repurposing shipped IDs or changing solvers.

## Commercial boundary

Core play needs **no Firebase project or backend**. Ordinary builds disable advertising and purchases. SDK adapters activate only when platform/configuration gates allow them.

The app contains the HTTPS client, and the Android verification service is implemented and locally tested in [`services/purchase_verifier`](../../../services/purchase_verifier/README.md). It uses Firebase Functions and a server-only Firestore ledger to verify Play evidence, acknowledge purchases, recover interrupted work and process refunds. Cloud deployment and Play authorization remain pending. Uncertain ownership suppresses forced ads while preserving play. Remove Ads is a nonconsumable; Android-to-iOS ownership transfer is not promised.

See [Monetization and release](MONETIZATION_AND_RELEASE.md) for policy, restoration, verifier contracts and real-store tests. Firebase hosts the separate verification service when deployed; it is not a core gameplay dependency.

## Builds and evidence

- Android targets API 36, minSdk 24. The exact signed +5 ad-free APK passed seven
  native gameplay/persistence checks on `PocketMayhem_API36_16K`, with API 36,
  16,384-byte pages, matching installed APK hash and empty crash buffer. The
  earlier API 34 and +3/+4 evidence is historical and retained separately.
- Signed AAB/APK builds use package `com.mellowtock.games.pocketmayhem`, version
  `1.0.0+5`, and the private upload key. `tools/build_release.sh` requires local
  signing configuration; there is no debug-key fallback. Ads and purchases are
  disabled in the submitted `ad-free` build. Its Play Production track is distinct
  from the helper's future monetized mode named `production`.
- The owner's 10 December screenshot confirms Production 5 is In review. Preserve
  those submitted artifacts and use code 6 or higher for a changed upload; do not
  rebuild/re-upload code 5 merely to resume development.
- The debug helper selects local JDK 17 without changing globally configured Java 25.
- Optimized browser smoke passed with zero JavaScript errors. Native and browser screenshots were inspected.
- Physical Android/Play-installed gameplay acceptance and live billing/consent
  acceptance remain unevidenced; future commerce is not a first-release blocker.
  The iOS scaffold retains `com.mellowtock.pocketmayhem`; no successful iOS native
  build or device validation is claimed.
- Configuration validation checks values/artifact consistency, not backend security or store approval.

Historical frozen source baseline on 9 December 2026: **1,308 Flutter tests passed
(1,221 physics/content, 47 persistence/progression, 23 UI/gestures and 17
monetization)**, plus **5 Python configuration tests**, **19 backend unit/adapter
and 3 Firestore emulator tests**, with analyzer clean. This is not the current
suite count. [Implementation status](IMPLEMENTATION_STATUS.md) records the +5
baseline and remaining physical-device/real-store evidence gaps.

| Change | Required evidence |
| --- | --- |
| Physics/level parameters | Canonical solutions, failure regressions, frame-rate consistency. |
| New board | Valid placements, actual solver success, fair failures, reachable controls, editorial review. |
| UI/navigation | Actual-font matrix, simulation flow, pause/retry, framing, drag/drop/swap/cancellation. |
| Save schema | Migration, corruption recovery, retained progress. |
| Ads/purchases | State/policy tests followed by native SDK/store acceptance. |
| Release configuration | Python gate, exact artifact inspection, signing, device QA. |
| Articulated mechanisms | Stable-engine evaluation before mass authoring. |

The full content and verification backend are now implemented. Passing local checks does not complete physical-device acceptance, cloud deployment, real store commerce or public release.
