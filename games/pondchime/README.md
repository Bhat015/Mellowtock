<div align="center">

# Pondchime

**Draw a loop. Make a song.**

A single-player musical puzzle by **MellowtockGames**.

[Research](docs/DESIGN.md) · [Roadmap](docs/PLAN.md) · [Dated progress](docs/STATUS.md) · [Art and sound](docs/art/README.md) · [Store listing](docs/store/README.md) · [Play release](docs/RELEASE.md) · [Later ads](docs/ADS.md)

</div>

Sail with Pip, a little otter in a paper boat. Visit three or more lilies,
circle the fireflies and return to your first pad. Each lily has its own note.
Pip sails your tune as the flowers open. A different starting lily, direction
or detour changes what you hear.

<p align="center">
  <img width="210" src="docs/media/native-home.png" alt="Pip in a paper boat on the Pondchime home screen">
  <img width="210" src="docs/media/native-path.png" alt="Sailing between lilies around a golden firefly">
  <img width="210" src="docs/media/native-song.png" alt="The flowers open as Pip performs the finished loop">
</p>
<p align="center"><em>Actual Android emulator gameplay · 0.1.0+1 debug preview</em></p>

[Watch 16 seconds of gameplay with sound](docs/media/pondchime.mp4)

## Try a loop

- Tap the lilies one by one or drag across them. Lift and resume whenever
  you like. The pale ring marks the first pad. Return there to finish.
- Keep gold fireflies inside and blue moths outside. Visit each pink lotus.
  If a trail crosses itself, undo a stop or use a free hint.
- Win with any valid song. Earn an optional pearl for a shortest route.
  Finishing a remix replaces the latest song and preserves the best score.
- Change the tempo, pause or play your Songbook as a concert. The concert
  plays each saved campaign song twice, then returns to the book.
- The daily pond varies 33 campaign layouts on a 132-day UTC cycle, with
  inverted pitches. Only the current day's song and draft are retained.
  Settings include mute and reduced motion. There is no timer or streak.

<p align="center">
  <img width="185" src="docs/media/pond28.png" alt="Dusk Bell with a moth and a pink lotus">
  <img width="185" src="docs/media/last-song.png" alt="Six-note loop playing on the last pond">
  <img width="185" src="docs/media/book.png" alt="Songbook after solving every campaign pond">
</p>
<p align="center"><em>Browser preview after playing through the campaign · <a href="docs/media/README.md">Capture details</a></em></p>

## Current state

**18 December 2026 · playable development preview.** 36 fixed ponds in
four chapters with [235 verified winning shapes](docs/CONTENT.md). Local
progress, saved drafts and sound. The first public release is planned to
remain free of ads and purchases. No ad, analytics, consent or billing SDK
is included. No public game page or Play release has been made.

Proposed Android release ID `com.mellowtock.games.pondchime`. Local Android
preview ID `com.mellowtock.games.pondchime.debug`. A debug install uses
separate storage. See [evidence and next steps](docs/STATUS.md).

## Run locally

From this directory with Flutter 3.41.4, Dart 3.11.1, Python 3.9+ and JDK
17 for Android. Run the browser preview with bundled renderer and fonts.

```sh
flutter pub get
bash tools/build_preview.sh
python3 -m http.server 8786 --bind 127.0.0.1 -d build/web
```

Open [the local preview](http://127.0.0.1:8786/). Browser storage and Android
saves are separate. Clearing local app or browser data removes the songs.

```sh
flutter analyze --no-pub
flutter test --no-pub
dart run tools/audit.dart
python3 tools/sounds.py --check
bash tools/android_debug.sh
```

The helper uses the local Android SDK, reads the version from pubspec,
updates ignored Android local properties and selects JDK 17 for this
process. Set `PONDCHIME_JAVA_HOME` if needed. Append `--offline` when all
Gradle dependencies are cached. The local output is
`build/app/outputs/flutter-apk/app-debug.apk`. Debug APKs are excluded from
Git. Release signing awaits a dedicated upload key.

## Code map

| Path | Responsibility |
| --- | --- |
| [game.dart](lib/game.dart) and [ponds.dart](lib/ponds.dart) | Pure Dart geometry, shortest completion hints, authored pond data and UTC variations. |
| [surface.dart](lib/surface.dart) and [water.dart](lib/water.dart) | Shared normalized coordinates for input, semantics and painting. Interpolated swipe hits, flowers, insect silhouettes, motion and paper boat. |
| [main.dart](lib/main.dart) and [screens.dart](lib/screens.dart) | Navigation, editing, help, beat timing, tempo, concert and lifecycle. |
| [journal.dart](lib/journal.dart) | Version 1 of `pondchime.journal` via SharedPreferencesAsync. Validate routes, preserve unreadable data and serialize writes. |
| [sound.dart](lib/sound.dart) | Ten preloaded WAVs, at most four simultaneous voices, silence on mute and background. |
| [tests](test/) and [audit](tools/audit.dart) | Campaign and daily solvability, input, recovery, notifications, playback and persistence. |
