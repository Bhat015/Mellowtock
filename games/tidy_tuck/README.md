<div align="center">

# Tidy Tuck

**Tuck every little thing into its perfect place.**

A cosy packing puzzle for all ages, by MellowtockGames.

[Game design](docs/GAME_DESIGN.md) · [What is built](docs/IMPLEMENTATION_STATUS.md) · [Monetisation plan](docs/MONETIZATION_PLAN.md) · [Store listing](docs/store/README.md) · [Play Console steps](docs/PLAY_CONSOLE_HANDOFF.md)

</div>

Drag spoons, pencils, socks and sandwiches into little boxes. Tap to turn them.
When the last thing slides into the last gap, the lid closes and Tuck the
dormouse stamps it **Tucked!** No timers, no lives, no way to lose.

**160 boxes · 8 rooms · a new Daily Tuck every day · Android first · Flutter + Dart · offline**

<p align="center">
  <img src="docs/media/gameplay.gif" width="270" alt="Actual Tidy Tuck gameplay: packing a toy chest with cars, a teddy and a duck who must sit next to her duckling">
</p>
<p align="center"><em>Actual browser-preview gameplay, quiet moments trimmed. <a href="docs/media/gameplay.mp4">MP4</a></em></p>

<p align="center">
  <img src="docs/media/browser/home.png" width="200" alt="Home: the next box, Daily Tuck and room progress">
  <img src="docs/media/browser/zones.png" width="200" alt="Toolbox box with blue-dotted, coral-striped and yellow-checked compartments">
  <img src="docs/media/browser/shapes.png" width="200" alt="A plus-shaped sewing tin half packed">
  <img src="docs/media/browser/tucked.png" width="200" alt="A closed suitcase stamped Tucked! with a Neat star">
</p>

## The rooms

| # | Room | New idea |
| --- | --- | --- |
| 1 | Kitchen Drawer | Drag and turn |
| 2 | Pencil Case | Things glued in place |
| 3 | Lunchbox | Drinks that must stay upright |
| 4 | Sewing Tin | Round tins, hearts and odd shapes |
| 5 | Toy Chest | Best friends must touch |
| 6 | Toolbox | Colour-and-pattern compartments |
| 7 | Suitcase | Everything together |
| 8 | Picnic Basket | The grand finale |

A room opens after 14 boxes in the one before. Every box was generated and
checked by a solver ([how](docs/LEVEL_GENERATION.md), [all 160](docs/LEVEL_REPORT.md)).

## Run it

Flutter 3.41.4, Dart 3.11, JDK 17 and the Android SDK.

```sh
cd games/tidy_tuck
flutter pub get
flutter run                     # on an Android device or emulator
flutter test                    # engine, controller, layout, progress, widgets
flutter build web --release     # browser preview used for captures
```

Signed release builds and checks:

```sh
python3 tools/create_upload_key.py         # once; never twice for an uploaded app
bash tools/build_release.sh ad-free        # store candidate (no ads, no purchases)
bash tools/build_release.sh ad-test        # Google sample ads, for testing only
python3 tools/android_smoke.py --apk build/releases/ad-free/tidy-tuck-ad-free.apk --reset
```

## Inside

| Path | What |
| --- | --- |
| `lib/game/` | Pure-Dart rules, solver, generator, hints, rooms, Daily Tuck |
| `lib/ui/` | Screens, the play surface, painters, finish sequence |
| `lib/services/` | Progress, sounds and haptics, catalog, monetisation |
| `assets/` | 87 item sprites, Tuck, icon, levels, synthesised audio, fonts |
| `tools/art/` | Code that draws every sprite, Tuck and the icon |
| `tools/store/` | Feature graphic and store screenshots |
| `docs/` | Design, architecture, art, levels, monetisation, release, store |

## Status (10 December 2026)

Game complete and tested; signed ad-free Android release built and played on
an Android 16 (API 36, 16 KB pages) emulator. Store listing assets ready.
**Not yet created in Play Console** — see [PLAY_CONSOLE_HANDOFF.md](docs/PLAY_CONSOLE_HANDOFF.md).
iOS is a scaffold only.

All art, sound and code are original to MellowtockGames. Fonts: Fredoka and
DM Sans (SIL Open Font License).
