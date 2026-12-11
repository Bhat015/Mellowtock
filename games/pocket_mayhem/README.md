<div align="center">

<img src="assets/images/app_icon.png" width="100" alt="Pocket Mayhem's mint-colored mascot holding a biscuit">

# Pocket Mayhem

**A little tinkering goes a long way.**

A cozy physics puzzle game from [MellowtockGames](../../README.md).

[See it play](#see-it-play) · [How to play](#how-to-play) · [Run locally](#development) · [Design and architecture](#design-and-architecture)

</div>

Deliver a biscuit through a delightfully overcomplicated little machine. Move a few pieces, choose an angle, and press **Let it roll**. A missed shot is an invitation to experiment: tweak, undo, and try again immediately.

**144 campaign puzzles across six worlds and a separate 30-puzzle daily collection are implemented.** This is an Android-first Flutter project with a browser preview; iOS has a scaffold but has not been built or tested. The ad-free Android release **1.0.0 (code 5) is in Google Play production review**, confirmed by the owner's 10 December 2026 screenshot. Public approval and availability are not yet confirmed.

**Next update (11 December):** source is **1.1.0+6** with a separate signed
sample-ad candidate. Store recovery and Remove Ads/ad interaction tests are
strengthened. Live ads/purchases still need external configuration and acceptance.
Follow the [next-update runbook](docs/NEXT_RELEASE.md); preserve submitted +5.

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

<p align="center">
  <img src="docs/media/world-factory-running.png" width="190" alt="Toybox Factory during a real delivery attempt">
  <img src="docs/media/world-clockwork.png" width="190" alt="Clockwork Loft with delayed switches and shutters">
  <img src="docs/media/world-carnival.png" width="190" alt="Rooftop Carnival puzzle planning">
  <img src="docs/media/world-finale.png" width="190" alt="Grand Contraption campaign finale">
</p>

The later-world gallery uses a progress fixture to access boards, then the real
controls and simulation. See [world capture provenance](docs/media/world-provenance.md).
[Android screenshots and store artwork](docs/store/README.md) are prepared separately.

## A small machine with room to experiment

- **Make a few meaningful changes.** Adjust up to three props using authored sockets and discrete angles.
- **Learn through motion.** Ramps, springs, fans, bounce pads, conveyor belts and linked switches/shutters create readable routes.
- **Try again freely.** Undo, reset, and retry without stamina, paid attempts, or waiting timers.
- **Pick up where you left off.** Progress, best results, settings, and unfinished arrangements save locally.
- **Keep it comfortable.** Music, effects, haptics, and decorative motion have separate controls; tap-based controls complement dragging.
- **Return for another little challenge.** Explore optional Craft/Remix routes, earn nine biscuit styles, or play the separate daily collection and its seven-day archive.

The daily catalog contains 30 authored boards and repeats on a UTC date schedule;
it does not promise a new unique puzzle forever. Missing a day loses no progress.
New worlds open after 18 ordinary deliveries in the preceding world. Craft and
Remix appear only on boards with validated optional goals; they are not awarded
for a hidden timer or refusing hints. Hints are free. Actual campaign duration
and first-time-player difficulty still need player feedback.

The new bounded mechanisms deliberately replace the earlier articulated-domino
and lever proposal. Shutters are discrete collision obstacles driven by contact
sensors and visible delays. The shipped game does not simulate rigid-body chains.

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

For future signed ad-free builds (AAB and APK), preserve the already submitted
+5 artifacts and increment the version code to at least 6 before a changed upload:

```sh
# Requires the established private upload key and ignored android/key.properties.
bash tools/build_release.sh ad-free
```

The current development machine already has its private upload key under
`~/.mellowtock/signing/`; back it up securely. `android/key.properties` is ignored.
On another machine, restore that existing signing configuration securely. Do not
run `create_upload_key.py` to replace the submitted app's signing identity; it is
an initial-setup utility, not a per-developer onboarding step.
Release signing never falls back to the Android development key. Use the named
copies and hash records under `build/releases/ad-free/`, `preview/` or `ad-test/`;
generic `build/app/outputs/` files are overwritten by the next build mode.
These are local files, not hosted GitHub downloads. The current
package is **`com.mellowtock.games.pocketmayhem`**. Submitted version **1.0.0+5** is on the
restored older developer account. Play has accepted the upload and its Production
release is **In review**. The newer account's draft remains unchanged.
[Release acceptance](docs/RELEASE_ACCEPTANCE.md) records that decision and the
separate ad-free, preview, official-test-ad, billing-test, combined monetization-test and production
build modes. `ad-free` and `preview` share `config/android.pending.json`; both
reject enabled ad flags or a purchase-verifier endpoint. The first-release files
are `build/releases/ad-free/pocket-mayhem-ad-free.aab` and the matching `.apk`.
The adjacent manifest records the actual build time, identity and hashes.
Preserve these submitted artifacts. Do not rebuild or re-upload code 5 without
a concrete need; a changed upload must use **version code 6 or higher**. The
commands above are reproducibility instructions, not an outstanding upload task.

The next-update source is **1.1.0+6**. Run `bash tools/build_release.sh ad-test`
for official sample ads without billing. Combined acceptance uses
`monetization-test` and a real verifier endpoint; see the next-update runbook.
These modes do not overwrite `build/releases/ad-free/`. Do not run the ad-free
helper against current source if you intend to retain that directory's +5 files.

The release helper synchronizes the version, uses JDK 17, builds both artifacts,
and checks signatures, APK ZIP alignment and 64-bit native-library alignment.
See the [Play Console handoff](docs/PLAY_CONSOLE_HANDOFF.md) for the store identity,
listing copy, product ID, private-key backup and commercial setup sequence.

### Run the checks

```sh
flutter analyze
flutter test
python3 tools/test_release_config.py
```

The test suites cover every shipped canonical solution, wrong starts, frame-rate
consistency, source perturbations for the expanded routes, mechanism activation,
mastery, save migration/recovery, daily dates, cosmetic state and monetization
policy. UI tests run real simulation and cover small phones, enlarged text,
dragging, pauses, final/daily exits and collection rendering. Exact final results
and their limits are in [Implementation status](docs/IMPLEMENTATION_STATUS.md).

The exact signed 1.0.0+5 ad-free APK passes gameplay and saved-progress checks on an API 36
emulator running with 16 KiB pages. Its installed hash matches the release manifest;
native Settings also confirms the advertising and purchase controls are absent.
The store phone screenshots are unedited 1080 × 1920 captures from this build.
The earlier verified +4 preview remains separately preserved. An earlier native diagnostic passed official
sample-ad loading, display and dismissal with child/G treatment. Physical Android
devices, iOS, live payments and the publisher's production ad/consent setup still
need acceptance checks; sample SDK results do not establish commercial readiness.

Browser capture and smoke tools live under `tools/browser/`. They use Playwright and an installed Chromium browser; set `POCKET_MAYHEM_BROWSER` to its executable path when using a different installation from the default Mac Brave path. The Android smoke runner, `tools/android_smoke.py`, is restricted to the dedicated test emulator. See the [implementation status](docs/IMPLEMENTATION_STATUS.md) for detailed evidence and limits.

## Under the hood

Flutter renders the interface and a custom-painted board. A pure-Dart kernel runs at a fixed **120 Hz**, modeling one circular biscuit, segment collisions, spring impulses, bounded fan forces, conveyor contact and explicit sensor circuits. Screen dimensions change the drawing scale, not the physical layout.

The game ships explicit authored data and solutions, not a runtime random-level
generator. Authoring/search tools and a per-board validation ledger live under
`tools/content/`. Local progress uses SharedPreferences;
there is no player account or cloud-save dependency. Legacy progress/drafts are
migrated without turning old timing stars into new mastery accomplishments.

## Monetization and release

The first public release is **ad-free, with no purchases**. Its age/ad-privacy
prompts, purchase offer and Restore purchases controls are hidden; Privacy policy,
Terms and Support remain available. The Dart controller does not start ad,
consent or purchase services in this mode. Native SDKs remain packaged, so store
disclosures still need to account for their presence and actual behavior.

A later update may add occasional interstitials after successful play and an
optional one-time **Remove Ads** purchase. Children and families are included:
advertising then requires a local-only age-range choice, and every range retains
child-directed treatment and G-rated ads. No birthdays are collected or persistent
banners planned. Retries remain free; restoration and ad-frequency protections
are already implemented for that future mode.

Core gameplay and the ad-free release need no Firebase project or server. Future sales require a secure service that verifies store evidence; both the client and the [verification backend](../../services/purchase_verifier/README.md) are implemented and locally tested. Backend deployment, Play product/API setup and actual purchase acceptance belong to the later monetized update. See the [monetization contract](docs/MONETIZATION_AND_RELEASE.md) and [account setup guide](docs/ACCOUNT_SETUP.md).

## Design and architecture

| Guide | Contents |
| --- | --- |
| [Project handoff](../../docs/PROJECT_HANDOFF.md) | Cross-repository continuation context, owner decisions and open work. |
| [Implementation status](docs/IMPLEMENTATION_STATUS.md) | Shipped inventory, verification evidence, and external release work. |
| [Release acceptance](docs/RELEASE_ACCEPTANCE.md) | Canonical artifact hashes, submitted production status and evidence limits. |
| [Play Console handoff](docs/PLAY_CONSOLE_HANDOFF.md) | What to do while review is pending and the retained setup reference. |
| [Architecture](docs/ARCHITECTURE.md) | Simulation, rendering, persistence, platform services, and engine limits. |
| [Game design](docs/GAME_DESIGN.md) | The experience, controls, accessibility, progression, and acceptance gates. |
| [Content plan](docs/CONTENT_PLAN.md) | Original editorial direction and the implemented content decision. |
| [Art direction](docs/ART_DIRECTION.md) | Workshop identity, asset provenance, and remaining visual work. |
| [Monetization and release](docs/MONETIZATION_AND_RELEASE.md) | Commercial configuration, verification backend, and store readiness. |

The `W1-01` style briefs preserve original editorial intent. The runtime campaign uses stable numeric IDs 1–144 and daily IDs 1001–1030. The current game registry is [`lib/game/levels.dart`](lib/game/levels.dart).

[← Back to MellowtockGames](../../README.md)
