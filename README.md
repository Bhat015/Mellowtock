<div align="center">

# MellowtockGames

**Little games. Lovely moments.**

Games for a few spare minutes, a clever idea, and one more try.

[Pocket Mayhem](games/pocket_mayhem/README.md) · [Tidy Tuck](games/tidy_tuck/README.md) · [Pondchime](games/pondchime/README.md) · [Studio website](apps/website/README.md) · [Run locally](#run-locally) · [Inside the project](#inside-the-project)

</div>

**Continuing the project? Start with the [project handoff](docs/PROJECT_HANDOFF.md)
and [agent instructions](AGENTS.md).** They document completed work, current release
evidence, where to make changes, and what remains. The [decision record](docs/DECISIONS.md)
explains the choices and links the development milestones.

**17 December 2026.** [Pocket Mayhem is available on Google Play](https://play.google.com/store/apps/details?id=com.mellowtock.games.pocketmayhem). Version **1.0.0 (5)** is ad-free. The signed **1.1.0 (7)** update introduces interstitials between campaign puzzles and an optional one-time Remove Ads purchase. The [release checklist](games/pocket_mayhem/docs/NEXT_RELEASE.md) covers the physical-phone test, store disclosures and submission.

**Tidy Tuck**, the second game, has completed its review fixes in source
**1.0.1+2**: **58 Flutter tests, 18 Python checks and analyzer pass**. Signed
ad-free release checks, nine API 36 / 16 KiB native checks and the +1→+2
save-upgrade check passed; the earlier +1 is preserved. This patch has not been
tested on a physical phone or uploaded to Play by this task.
The owner reports testing/review, while exact Play status and public availability
remain unconfirmed. [Review and fixes →](games/tidy_tuck/docs/REVIEW_2026-12-11.md)
[Meet Tidy Tuck →](games/tidy_tuck/README.md)

## Meet Pondchime

Pip is an otter with a paper boat. Draw a loop around the fireflies and
listen as Pip sails your melody. Try a shorter route for a pearl or keep
the longer tune in your Songbook.

**36 ponds · Daily variation · Solo concerts · Ad-free Android preview**

<p align="center">
  <img src="games/pondchime/docs/media/native-path.png" width="205" alt="Pip drawing a golden path around a firefly on Android">
  <img src="games/pondchime/docs/media/native-song.png" width="205" alt="A finished loop blooming into flowers on Android">
</p>

Android emulator captures from the **0.1.0+1** debug preview on 18 December
2026. Physical phone testing and Play release are pending.
[Watch with sound](games/pondchime/docs/media/pondchime.mp4) · [Run it](games/pondchime/README.md) · [Research](games/pondchime/docs/DESIGN.md) · [Progress](games/pondchime/docs/STATUS.md) · [Release plan](games/pondchime/docs/PLAN.md)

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
content. The ad-free Android release has been built, checked and submitted.
Advertising and purchases are deferred to a later update. iOS has a
scaffold but remains a later native-validation and release step. The Android release is available on Google Play.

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

## Meet Tidy Tuck

A spoon here. A cookie there. One very satisfying click.

**Tidy Tuck** is a cosy packing puzzle for all ages. Drag everyday things into
little boxes, tap to turn them, and find the arrangement where everything fits.
When the last thing slides in, the lid closes and Tuck the dormouse stamps it
**Tucked!**

**160 boxes in 8 rooms · Daily Tuck** · **Android first** · **Flutter + Dart** · **Offline**

<p align="center">
  <img src="games/tidy_tuck/docs/media/gameplay.gif" width="250" alt="Actual Tidy Tuck gameplay: packing a toy chest">
</p>

<p align="center"><em>Actual browser-preview gameplay.</em></p>

[Game overview →](games/tidy_tuck/README.md) · [Monetisation plan →](games/tidy_tuck/docs/MONETIZATION_PLAN.md) · [Play Console steps →](games/tidy_tuck/docs/PLAY_CONSOLE_HANDOFF.md)

## Inside the project

```text
Mellowtock/
├── AGENTS.md
├── README.md
├── docs/               # Project handoff and durable decision history
├── apps/
│   └── website/        # Static studio, game, support and policy pages
│       ├── src/        # HTML templates, shared metadata and policy content
│       ├── public/     # Self-hosted artwork, footage, fonts and scripts
│       └── tools/      # Build, local preview and validation
├── services/
│   └── purchase_verifier/ # Google Play verification, refunds and recovery
└── games/
    ├── pondchime/      # Musical lily-pad puzzle and local Songbook
    ├── tidy_tuck/      # Cosy packing puzzle (same layout as below)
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
the first game in this monorepo, Tidy Tuck the second and Pondchime the third.

| Explore | What you will find |
| --- | --- |
| [Project handoff](docs/PROJECT_HANDOFF.md) | Current state, evidence boundaries, resource identities, code map and next steps for another agent. |
| [Decision record](docs/DECISIONS.md) | Product, technical and publishing decisions, including the ad-free first release and restored account route. |
| [Studio website](apps/website/README.md) | Static-site development, asset provenance, policy scope and Firebase Hosting deployment. |
| [Architecture](games/pocket_mayhem/docs/ARCHITECTURE.md) | The fixed-step physics kernel, rendering, local saves, and platform boundaries. |
| [Game design](games/pocket_mayhem/docs/GAME_DESIGN.md) | The experience, visual direction, and product goals. |
| [Content plan](games/pocket_mayhem/docs/CONTENT_PLAN.md) | Original campaign direction, mastery objectives, and authored puzzle workflow. |
| [Art direction](games/pocket_mayhem/docs/ART_DIRECTION.md) | Visual identity and asset provenance. |
| [Release guide](games/pocket_mayhem/docs/MONETIZATION_AND_RELEASE.md) | Store configuration, purchase verification, and release requirements. |

## Project status

The signed 1.1.0 (7) candidate passed the analyzer, 1,374 Flutter tests and 19 configuration tests. Its Android API 36 build passed signature, native packaging and 16 KB alignment checks. The dedicated emulator retained progress when updating directly from 1.0.0 (5). The owner completed checkout on build 7 and the verifier confirmed acknowledgement. Same-account restore, test-order revocation and publisher-specific ad delivery remain to be checked. See the [release record](games/pocket_mayhem/docs/RELEASE_ACCEPTANCE.md).

Core gameplay needs no account or backend. The owner confirmed ages 6 and up, including
children and families, as the intended audience. The ad-free launch hides
age/advertising and purchase controls. Future advertising builds retain a local
age choice, child/G ad treatment and grown-up purchase entry; these do not
certify age or establish verifiable parental consent. There
are no banner ads. The first public release is ad-free with no purchases.
Occasional interstitials and a one-time Remove Ads purchase are planned for a
later update. See the [payment deployment record](services/purchase_verifier/DEPLOYMENT.md).

The restored publisher account owns the public listing for `com.mellowtock.games.pocketmayhem`. Use that existing app when uploading updates.

## Purchase verification

The [Android purchase service](services/purchase_verifier/README.md) implements
Google Play verification, durable acknowledgements, refund notifications and
recovery. The [deployment handoff](services/purchase_verifier/DEPLOYMENT.md) records
cloud setup, signing and the remaining Play checks. The
[purchase acceptance runbook](services/purchase_verifier/ACCEPTANCE.md) covers
the separate billing-test build and actual purchase/refund/restore evidence.
Gameplay needs no backend.

[Play Console handoff →](games/pocket_mayhem/docs/PLAY_CONSOLE_HANDOFF.md)
