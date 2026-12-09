# Pocket Mayhem

A warm physics puzzle game: adjust a few pieces, press **Let it roll**, and deliver a biscuit through an unnecessarily clever machine.

Publisher brand selected: **Mellowtock Games**. Domain and individual Play Console setup are in progress; see [Account setup](docs/ACCOUNT_SETUP.md).

**Current preview: 24 authored puzzles. Planned release: 144 puzzles across six worlds.** Android is first. The Flutter project keeps an iOS path open, but iOS has not been built or tested.

## Play the preview

[Android preview APK](artifacts/pocket-mayhem-preview.apk) — approximately **25 MB**, for **ARM64 Android devices, API 24+**. This optimized build is signed with an Android development key for local installation. It is not a Play Store upload artifact. Ads and purchases are disabled.

SHA-256: `2fd4dc10ccba5501cf0995e6b84ad5762c196ec33349c2045ce22d6a1ce398dd`

The APK passed a smoke test on the dedicated `PocketMayhem_API34` emulator: launch, tutorial delivery, next puzzle, wrong-arrangement failure, retry, and persisted progress. Physical Android devices and an API 36 runtime have not yet been tested. Progress is local; uninstalling a played preview removes it.

The browser preview is at **http://127.0.0.1:8765** while its local server is running. The optimized browser smoke passed with zero JavaScript errors. Native and browser screenshots were inspected. Browser play does not verify native billing, consent, audio, or device performance.

## What is playable

- Twenty-four individual boards with authored starting arrangements and canonical solutions.
- Three actual mechanism types: ramps, springs, and fans.
- Socket movement, drag/tap placement, discrete rotation, undo, immediate retry, and pause.
- Saved progress and drafts, hints, best results, and prototype stars.
- A daily replay selected from existing campaign puzzles.
- Illustrated workshop art, mascot, effects, sound cues, and separate sound/haptics/reduced-motion settings.

Dominoes, gates, levers, six complete worlds, authored alternate-route mastery, and a separate daily remix catalog remain planned. Daily replay is not a unique new puzzle every day. The proposed 8–12 hour experience remains unmeasured.

## Run locally

Run commands from the repository root with Flutter on `PATH`. The baseline is Flutter 3.41.4, Dart 3.11.1, Android SDK 36, and JDK 17 for Gradle. Resolved dependencies are recorded in `pubspec.lock`.

Development web preview:

```sh
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765
```

Alternatively, reproduce the optimized preview currently being served:

```sh
flutter build web --release
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/web
```

Only one server can occupy that port. Both commands bind to this machine's loopback interface.

## Android builds

The verified debug build uses this helper. It selects an installed **JDK 17** without changing the global Flutter configuration, which currently points to Java 25:

```sh
bash tools/build_android.sh
```

To select another installed JDK 17, provide its directory through `POCKET_MAYHEM_JAVA_HOME`. The helper runs the debug Gradle build; APK outputs are under `build/app/outputs/`.

Production signing has **no debug-key fallback**. Without the owner's `android/key.properties`, a release stays unsigned. The preview was signed separately with the development key. Production needs a private upload key, signed Android App Bundle, completed configuration, and store testing.

## Verification

Completed on 8 December 2026: **153 Flutter tests and 5 Python tests passed**, plus browser and native API 34 emulator smoke checks.

| Suite | Passing tests | Coverage |
| --- | ---: | --- |
| Physics/content | 99 | Solutions, failures, collisions/goals, fixed-step consistency. |
| Monetization | 17 | Ad policy, ownership/verification state, default-disabled behavior. |
| UI/persistence | 37 | Real wins, controls, navigation, pause, small screens, enlarged text, stable framing, drag/swap/cancel gestures, saves, corrupt-data recovery. |
| Python configuration | 5 | Rejecting invalid production configuration. |

```sh
flutter analyze
flutter test
python3 tools/test_release_config.py
```

UI tests load the shipped fonts and check 320 × 640 and 390 × 844 viewports at 1.0× and 1.5× text scale. Every current board is checked for reachable controls at the smaller size with enlarged text. These tests do not establish live payments or real ad rendering.

The browser harness uses installed Brave and a running preview:

```sh
npm --prefix tools/browser ci
node tools/browser/smoke.cjs
```

It records screenshots under `artifacts/screenshots/` and reports browser errors. Its Brave path is specific to this Mac. `tools/android_smoke.py` targets the dedicated Android test emulator; inspect its arguments before running it. The emulator was stopped after the successful check.

## Backend and public release

Core play and saves need **no Firebase project or backend**. AdMob, consent, one-time Remove Ads, and restoration adapters exist, but ordinary builds keep ads and sales off.

Production sales require a secure service that verifies store evidence with Google. The HTTP client exists; the backend is not deployed. Firebase is a possible hosting choice, not a gameplay dependency.

Neither Play Console nor AdMob accounts exist yet. Follow [Account setup](docs/ACCOUNT_SETUP.md). Account verification, required closed testing, real purchase/ad/consent tests, physical-device QA, production signing, and store review remain release gates. iOS work remains separate.

## Project guide

| Document | Purpose |
| --- | --- |
| [Implementation status](docs/IMPLEMENTATION_STATUS.md) | Actual inventory, completed checks, remaining work. |
| [Architecture](docs/ARCHITECTURE.md) | Code boundaries, physics limits, engine evaluation before complex mechanisms. |
| [Game design](docs/GAME_DESIGN.md) | Goals, controls, visuals, commercial promises, acceptance gates. |
| [Content plan](docs/CONTENT_PLAN.md) | Future 144-puzzle editorial plan, mastery, daily catalog, duration hypotheses. |
| [Art direction](docs/ART_DIRECTION.md) | Asset provenance, identity, remaining polish. |
| [Monetization and release](docs/MONETIZATION_AND_RELEASE.md) | Exact policy, verification contract, configuration, release checks. |
| [Account setup](docs/ACCOUNT_SETUP.md) | Owner steps for Play Console and AdMob. |

Next: player testing, editorial refinement, an engine decision for articulated mechanisms, campaign production, commercial setup, and device/store verification. These are acceptance gates, not a weekly schedule.
