<div align="center">

# Tidy Tuck

**Tuck every little thing into its perfect place.**

A cosy packing puzzle for all ages, by MellowtockGames.

[Game design](docs/GAME_DESIGN.md) · [What is built](docs/IMPLEMENTATION_STATUS.md) · [Monetisation plan](docs/MONETIZATION_PLAN.md) · [Store listing](docs/store/README.md) · [Play Console steps](docs/PLAY_CONSOLE_HANDOFF.md)

</div>

Drag spoons, pencils, socks and sandwiches into little boxes. Tap to turn them.
When the last thing slides into the last gap, the lid closes and Tuck the
dormouse stamps it **Tucked!** No timers, no lives, no way to lose.

**160 boxes · 8 rooms · Daily Tuck · Android first · Flutter + Dart · offline**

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
Daily Tuck is generated offline for the date; mechanical layouts can repeat.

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
# Restore this game’s existing private upload key and android/key.properties on a fresh machine.
bash tools/build_release.sh ad-free        # store candidate (no ads, no purchases)
bash tools/build_release.sh ad-test        # Google sample ads, for testing only
python3 tools/android_smoke.py --apk build/releases/ad-free/tidy-tuck-ad-free.apk --reset
```

The original `1.0.0+1` artifacts are preserved in local
`build/releases/ad-free-v1/`. Current **1.0.1+2** signed ad-free artifacts pass
release and API 36 / 16 KiB native checks. The new artifacts are in
`build/releases/ad-free/`. These ignored folders are not GitHub downloads.
Consult [release acceptance](docs/RELEASE_ACCEPTANCE.md) before selecting an
artifact, and preserve the existing upload key rather than creating another.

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

## Status (11 December 2026)

The source review fixes are complete: **58 Flutter tests**, **18 Python release
checks** and analyzer pass. Saves now expose failures and support retry; hints
and drafts retain correct state, policy links open directly, and reduced-motion
and narrow-screen issues are corrected. See [the dated review](docs/REVIEW_2026-12-11.md).

The signed **1.0.1+2** AAB/APK pass release checks, and the APK passes all nine
native smoke checks on API 36 with 16 KiB pages. Installing it over +1 retained
completed box 1 and a partial box 2 draft. The +1 artifacts remain preserved.
See [release acceptance](docs/RELEASE_ACCEPTANCE.md) for exact evidence.
The owner reports testing/review; the exact Play submission state and public
availability remain unconfirmed. No physical-phone test or Play upload was
performed for this patch. Follow the
[Console handoff](docs/PLAY_CONSOLE_HANDOFF.md) after checking the existing app.
Physical-phone testing is not recorded; iOS remains a scaffold.

All art, sound and code are original to MellowtockGames. Fonts: Fredoka and
DM Sans (SIL Open Font License).
