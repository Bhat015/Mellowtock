<div align="center">

# MellowtockGames

**Little games. Lovely moments.**

Games for a few spare minutes, a clever idea, and one more try.

[Explore Pocket Mayhem](games/pocket_mayhem/README.md) · [Studio website](apps/website/README.md) · [Run locally](#run-locally) · [Inside the project](#inside-the-project)

</div>

## Meet Pocket Mayhem

A biscuit. A few clever changes. An unnecessarily brilliant machine.

**Pocket Mayhem** is a cozy contraption puzzle game. Position a ramp, aim a fan, give a spring a little tilt, and watch your biscuit find its way into the bowl. Experiment, undo, and try again at your own pace.

**144 campaign puzzles · 30 daily puzzles** · **Android first** · **Flutter + Dart** · **Offline core**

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

<p align="center">
  <img src="games/pocket_mayhem/docs/media/world-factory-running.png" width="220" alt="A biscuit moving through the Toybox Factory machine">
  <img src="games/pocket_mayhem/docs/media/world-finale.png" width="220" alt="The Grand Contraption finale with linked switches and shutters">
</p>

Later-world captures use a documented progress fixture to open the boards; arrangements and wins use the actual controls and physics. [Capture details](games/pocket_mayhem/docs/media/world-provenance.md).

The game includes six worlds, ramps, springs, fans, bounce pads, conveyor belts,
lettered switches and timed shutters. Optional authored mastery routes, nine
earned biscuit styles, a seven-day daily archive and local saves give players
reasons to return. The daily collection rotates; it is not infinite generated
content. Android release artifacts are built locally, with advertising and sales
gated until the Play product and verification service are configured. iOS has a
scaffold but remains a later native-validation and release step. There is no
public app-store release yet.

[Game overview and controls →](games/pocket_mayhem/README.md) · [What is implemented →](games/pocket_mayhem/docs/IMPLEMENTATION_STATUS.md)

## Studio website

[![MellowtockGames studio homepage](apps/website/docs/media/studio.webp)](https://mellowtock.web.app/)

The [MellowtockGames website](apps/website/README.md) introduces the studio and
Pocket Mayhem, with actual gameplay footage, support details, a privacy policy
and terms. It is a static site built with Node.js 20 or newer and no npm
dependencies. It is live at
[mellowtock.web.app](https://mellowtock.web.app); the website README documents
build, preview, validation and Firebase Hosting deployment commands.

The website presents the current game and release status. It does not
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
├── services/
│   └── purchase_verifier/ # Google Play verification, refunds and recovery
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
| [Content plan](games/pocket_mayhem/docs/CONTENT_PLAN.md) | Original campaign direction, mastery objectives, and authored puzzle workflow. |
| [Art direction](games/pocket_mayhem/docs/ART_DIRECTION.md) | Visual identity and asset provenance. |
| [Release guide](games/pocket_mayhem/docs/MONETIZATION_AND_RELEASE.md) | Store configuration, purchase verification, and release requirements. |

## Project status

Pocket Mayhem's current source is **1.0.0+5** and passes **1,367 Flutter tests and
17 Python configuration tests**. The purchase service passes **26 unit/adapter/probe
tests and 4 Firestore emulator tests**, retained for the later monetized update.
The signed ad-free AAB/APK use `com.mellowtock.games.pocketmayhem`, target API 36,
and pass signature, merged-manifest, ZIP and 16 KiB native-library alignment checks.
Exact artifact and native acceptance evidence is in the
[release record](games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md).
Physical-device playtesting, Play delivery and Google review remain first-release
steps; iOS validation and real commerce acceptance are separate later work.

Core gameplay needs no account or backend. The owner confirmed ages 6 and up, including
children and families, as the intended audience. The ad-free launch hides
age/advertising and purchase controls. Future advertising builds retain a local
age choice, child/G ad treatment and grown-up purchase entry; these do not
certify age or establish verifiable parental consent. There
are no banner ads. The first public release is ad-free with no purchases.
Occasional interstitials and a one-time Remove Ads purchase are planned for a
later update; cloud purchase verification is deferred until then.

The owner's older Play account is restored. The selected publishing route is a
fresh app there using `com.mellowtock.games.pocketmayhem`; the previous draft on
the newly created account remains separate. Package availability still needs
confirmation through the first accepted Play upload. No public release or live
purchase acceptance is claimed.

## Purchase verification

The [Android purchase service](services/purchase_verifier/README.md) implements
Google Play verification, durable acknowledgements, refund notifications and
recovery. Its local tests pass; deployment, Play permissions and real store
acceptance tests remain part of commercial setup. The
[purchase acceptance runbook](services/purchase_verifier/ACCEPTANCE.md) covers
the separate billing-test build and actual purchase/refund/restore evidence.
Gameplay needs no backend.

[Play Console handoff →](games/pocket_mayhem/docs/PLAY_CONSOLE_HANDOFF.md)
