<div align="center">

<img src="assets/images/app_icon.png" width="100" alt="Pocket Mayhem's mint-colored mascot holding a biscuit">

# Pocket Mayhem

**A little tinkering goes a long way.**

A cozy physics puzzle game from [Mellowtock Games](../../README.md).

[See it play](#see-it-play) · [How to play](#how-to-play) · [Run locally](#development) · [Design and architecture](#design-and-architecture)

</div>

Deliver a biscuit through a delightfully overcomplicated little machine. Move a few pieces, choose an angle, and press **Let it roll**. A missed shot is an invitation to experiment: tweak, undo, and try again immediately.

**24 authored puzzles are playable today.** The full campaign is planned for **144 puzzles across six worlds**. This is an Android-first Flutter project with a browser preview; iOS has a scaffold but has not been built or tested. There is no app-store release yet.

## See it play

<p align="center">
  <img src="docs/media/gameplay.gif" width="340" alt="Actual Pocket Mayhem gameplay showing a biscuit rolling through a contraption into a bowl">
</p>

<p align="center"><a href="docs/media/gameplay.mp4">Watch the gameplay video</a></p>

<p align="center">
  <img src="docs/media/home.png" width="220" alt="The workshop home screen with the play button and puzzle progress">
  <img src="docs/media/puzzle.png" width="220" alt="Planning a biscuit delivery using the game's editable pieces">
  <img src="docs/media/delivery.png" width="220" alt="The delivery celebration after solving a puzzle">
</p>

<p align="center"><em>Actual screenshots and gameplay captured from the browser preview.</em></p>

## A small machine with room to experiment

- **Make a few meaningful changes.** Adjust up to three props using authored sockets and discrete angles.
- **Learn through motion.** Ramps redirect, springs bounce, and fans push the biscuit along its route.
- **Try again freely.** Undo, reset, and retry without stamina, paid attempts, or waiting timers.
- **Pick up where you left off.** Progress, best results, settings, and unfinished arrangements save locally.
- **Keep it comfortable.** Sound, haptics, and decorative motion have separate controls; tap-based controls complement dragging.
- **Return for another little challenge.** Revisit completed puzzles or play the daily selection from the existing campaign.

Daily mode currently replays authored campaign puzzles; it does not generate a unique new puzzle every day. Prototype stars reward delivery, avoiding hints, and an efficient simulation time. The planned alternate-route mastery, new worlds, dominoes, gates, levers, and separate daily remix catalog are future work. The proposed 8–12 hour campaign duration has not been established.

## How to play

| Action | Control |
| --- | --- |
| Select a piece | Tap its button or the piece on the board. |
| Move it | Drag to a numbered socket, or use the **Spot** button. |
| Change its angle | Use the rotate-left and rotate-right buttons. |
| Reverse an edit | Tap **Undo**. |
| Get a suggestion | Tap the lightbulb. |
| Run the machine | Press **Let it roll**. |
| Try another arrangement | Reset during play or choose **Tweak & try again** after a miss. |
| Take a break | Pause; progress remains saved on this device. |

Dropping onto an occupied socket swaps compatible pieces. Canceling a drag preserves the original arrangement. The opening tutorial starts with a working setup so you can see the goal before tackling the puzzles that need an edit.

## Development

### Start the browser preview

Prerequisites: Flutter on `PATH` and a compatible SDK. The current baseline is **Flutter 3.41.4 / Dart 3.11.1**; resolved dependencies are in `pubspec.lock`.

From the **Mellowtock monorepo root**:

```sh
cd games/pocket_mayhem
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765
```

Open **http://127.0.0.1:8765** once the server is ready. This runs locally; no public demo service is implied. All remaining commands below run from `games/pocket_mayhem/`.

For an optimized browser build:

```sh
flutter build web --release
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/web
```

Run only one server on the selected port.

### Build for Android

Install the Android SDK and a compatible **JDK 17**. The project targets API 36 with minSdk 24. The helper builds a debug APK and selects JDK 17 without changing global Flutter settings:

```sh
bash tools/build_android.sh
```

On macOS it can locate an installed JDK 17. Elsewhere, or to choose a specific installation, set `POCKET_MAYHEM_JAVA_HOME` to its directory. Generated APKs are under `build/app/outputs/`.

The helper creates ignored `android/local.properties` for a fresh clone. Set `ANDROID_HOME` if your Android SDK is outside its default macOS/Linux location. If `flutter` on `PATH` is a wrapper rather than the SDK executable, set `POCKET_MAYHEM_FLUTTER_ROOT` to the SDK directory. Python 3 is required by the helper.

Production signing uses private configuration in `android/key.properties`. Without it, release output remains unsigned; there is no automatic debug-signing fallback. A store release requires a signed Android App Bundle and the configuration described in the [release guide](docs/MONETIZATION_AND_RELEASE.md). Development-signed APKs and local build outputs are not published downloads in this repository.

### Run the checks

```sh
flutter analyze
flutter test
python3 tools/test_release_config.py
```

| Suite | Tests in the current baseline | What it exercises |
| --- | ---: | --- |
| Physics and content | 99 | Canonical solutions, failures, goal entry, collisions, and frame-rate consistency. |
| Monetization | 17 | Ad eligibility, purchase-verification state, restoration, and default-disabled behavior. |
| UI and persistence | 37 | Real wins, navigation, pause, framing, small screens, enlarged text, drag/swap/cancel, saves, and corruption recovery. |
| Python release configuration | 5 | Rejection of invalid production configuration. |

The **153 Flutter tests** include layouts at 320 × 640 and 390 × 844 with shipped fonts and enlarged text. Browser and Android API 34 emulator smoke checks cover the opening play loop. Physical Android devices, an API 36 runtime, iOS, live payments, and real consent/ad flows still need verification.

Browser capture and smoke tools live under `tools/browser/`. They use Playwright and an installed Chromium browser; set `POCKET_MAYHEM_BROWSER` to its executable path when using a different installation from the default Mac Brave path. The Android smoke runner, `tools/android_smoke.py`, is restricted to the dedicated test emulator. See the [implementation status](docs/IMPLEMENTATION_STATUS.md) for detailed evidence and limits.

## Under the hood

Flutter renders the interface and a custom-painted board. A pure-Dart kernel runs at a fixed **120 Hz**, modeling one circular biscuit, segment collisions, spring impulses, and bounded fan forces. Screen dimensions change the drawing scale, not the physical layout.

This kernel deliberately serves the current three mechanisms. Articulated levers and domino chains require the [physics-engine evaluation](docs/ARCHITECTURE.md#engine-decision-before-dominoes-and-levers) before scaling the campaign. Local progress uses SharedPreferences; there is no account or cloud-save dependency.

## Monetization and release

Ordinary builds have **ads and purchases disabled**. The intended release model uses occasional interstitials after successful play and a one-time **Remove Ads** purchase. Retries remain free, and the implementation includes explicit restoration and ad-frequency protections.

Core gameplay needs no Firebase project or server. Production sales require a secure service that verifies store evidence; the client adapter exists, but that backend and real store configuration remain release work. See the [monetization contract](docs/MONETIZATION_AND_RELEASE.md) and [account setup guide](docs/ACCOUNT_SETUP.md).

## Design and architecture

| Guide | Contents |
| --- | --- |
| [Implementation status](docs/IMPLEMENTATION_STATUS.md) | Actual 24-puzzle inventory, tested behavior, and remaining work. |
| [Architecture](docs/ARCHITECTURE.md) | Simulation, rendering, persistence, platform services, and engine limits. |
| [Game design](docs/GAME_DESIGN.md) | The experience, controls, accessibility, progression, and acceptance gates. |
| [Content plan](docs/CONTENT_PLAN.md) | Future 144-puzzle editorial briefs and content validation. |
| [Art direction](docs/ART_DIRECTION.md) | Workshop identity, asset provenance, and remaining visual work. |
| [Monetization and release](docs/MONETIZATION_AND_RELEASE.md) | Commercial configuration, verification backend, and store readiness. |

The `W1-01` style briefs in the content plan are editorial goals, not the current runtime level IDs. The current game registry is [`lib/game/levels.dart`](lib/game/levels.dart).

[← Back to Mellowtock Games](../../README.md)
