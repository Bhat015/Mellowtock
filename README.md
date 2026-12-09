<div align="center">

# Mellowtock Games

**Little games. Lovely moments.**

Games for a few spare minutes, a clever idea, and one more try.

[Explore Pocket Mayhem](games/pocket_mayhem/README.md) · [Studio website](apps/website/README.md) · [Run locally](#run-locally) · [Inside the project](#inside-the-project)

</div>

## Meet Pocket Mayhem

A biscuit. A few clever changes. An unnecessarily brilliant machine.

**Pocket Mayhem** is a cozy contraption puzzle game. Position a ramp, aim a fan, give a spring a little tilt, and watch your biscuit find its way into the bowl. Experiment, undo, and try again at your own pace.

**24 playable puzzles** · **Android first** · **Flutter + Dart** · **Offline core**

<p align="center">
  <img src="games/pocket_mayhem/docs/media/gameplay.gif" width="300" alt="Actual Pocket Mayhem gameplay: arranging a contraption and delivering a biscuit into its bowl">
</p>

<p align="center">
  <a href="games/pocket_mayhem/docs/media/gameplay.mp4">Watch the gameplay video</a>
</p>

<p align="center">
  <img src="games/pocket_mayhem/docs/media/home.png" width="220" alt="Pocket Mayhem workshop home screen">
  <img src="games/pocket_mayhem/docs/media/puzzle.png" width="220" alt="A playable biscuit contraption with ramp, rotation, and launch controls">
  <img src="games/pocket_mayhem/docs/media/delivery.png" width="220" alt="A successful delivery and the next-puzzle action">
</p>

<p align="center"><em>Actual screenshots and gameplay from the current browser preview.</em></p>

The current preview includes ramps, springs, fans, saved progress, hints, and daily replays. The larger campaign targets **144 puzzles across six worlds**; those additional puzzles and mechanisms are still in development. iOS support is planned, with its scaffold present but untested. The game is not yet available in an app store.

[Game overview and controls →](games/pocket_mayhem/README.md) · [What is implemented →](games/pocket_mayhem/docs/IMPLEMENTATION_STATUS.md)

## Studio website

[![Mellowtock Games studio homepage](apps/website/docs/media/studio.webp)](https://mellowtock.web.app/)

The [Mellowtock Games website](apps/website/README.md) introduces the studio and
Pocket Mayhem, with actual gameplay footage, support details, a privacy policy
and terms. It is a static site built with Node.js 20 or newer and no npm
dependencies. It is live at
[mellowtock.web.app](https://mellowtock.web.app); the website README documents
build, preview, validation and Firebase Hosting deployment commands.

The website presents the current preview and development plans. It does not
host a playable game or sell products. Public support is available at
[ganeshbhat051@gmail.com](mailto:ganeshbhat051@gmail.com).

## Run locally

Install Flutter and use a compatible SDK; this project currently uses Flutter 3.41.4 / Dart 3.11.1. Starting from this monorepo's root:

```sh
cd games/pocket_mayhem
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765
```

Open **http://127.0.0.1:8765** after the server starts. This address is local to your computer; it is not a hosted public demo.

For Android builds, device setup, and verification commands, see the [game README](games/pocket_mayhem/README.md#development).

## Inside the project

```text
Mellowtock/
├── README.md
├── apps/
│   └── website/        # Static studio, game, support and policy pages
│       ├── src/        # HTML templates, shared metadata and policy content
│       ├── public/     # Self-hosted artwork, footage, fonts and scripts
│       └── tools/      # Build, local preview and validation
└── games/
    └── pocket_mayhem/
        ├── lib/        # Gameplay, interface, and platform services
        ├── assets/     # Art, fonts, and sound
        ├── docs/       # Design, architecture, release guides, and media
        ├── test/       # Physics, UI, persistence, and monetization tests
        ├── tools/      # Builds, captures, and validation
        ├── android/
        ├── ios/
        └── web/
```

Each game lives in its own directory with its own dependencies, documentation,
and build commands. Studio applications live under `apps/`. Pocket Mayhem is
the first game in this monorepo.

| Explore | What you will find |
| --- | --- |
| [Studio website](apps/website/README.md) | Static-site development, asset provenance, policy scope and Firebase Hosting deployment. |
| [Architecture](games/pocket_mayhem/docs/ARCHITECTURE.md) | The fixed-step physics kernel, rendering, local saves, and platform boundaries. |
| [Game design](games/pocket_mayhem/docs/GAME_DESIGN.md) | The experience, visual direction, and product goals. |
| [Content plan](games/pocket_mayhem/docs/CONTENT_PLAN.md) | The planned campaign, mastery objectives, and authored puzzle workflow. |
| [Art direction](games/pocket_mayhem/docs/ART_DIRECTION.md) | Visual identity and asset provenance. |
| [Release guide](games/pocket_mayhem/docs/MONETIZATION_AND_RELEASE.md) | Store configuration, purchase verification, and release requirements. |

## Project status

Pocket Mayhem's validation baseline is **153 Flutter tests and 5 Python tests**, with browser and Android API 34 emulator smoke checks. Physical-device profiling, iOS testing, the complete campaign, and commercial release work remain ahead.

Core gameplay needs no account or backend. Ads and purchases are disabled by default. The intended commercial model is occasional interstitials plus a one-time Remove Ads purchase; real sales require store setup and a secure purchase-verification service.
