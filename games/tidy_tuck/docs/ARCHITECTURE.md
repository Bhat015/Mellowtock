# Tidy Tuck — Architecture

Flutter 3.41 / Dart 3.11, Android first. The game is drawn with ordinary
Flutter widgets and `CustomPainter`s; there is no game engine. Rules, solver
and level generation are pure Dart with no Flutter imports, so they run in
tests, in tools and in background isolates.

```
lib/
  main.dart                     start-up: prefs, catalog, services, app
  game/                         pure Dart: the rules and the content
    shapes.dart                 Cell, Shape (normalised squares), 90° rotations
    items.dart                  87 item kinds: footprint, name, felt tint, "this way up"
    level.dart                  Level (mask, zones, pieces, fixed items, solution), JSON
    board.dart                  BoardState: fits / place / remove / turn / pairs / complete
    solver.dart                 exact-cover solver, difficulty score
    generator.dart              BoxGenerator: plans, cuts, rates and curates boxes
    hint.dart                   findHint: keeps correct work, points at one placement
    rooms.dart                  the 8 rooms (ids are a save contract)
    daily.dart                  Daily Tuck: same box for a given date, generated offline
    campaign.dart               reads/writes assets/levels/campaign.json
    rng.dart                    mulberry32, identical on VM and web
  services/
    app_services.dart           bundle of long-lived services
    progress.dart               everything remembered (SharedPreferences, on device)
    catalog.dart                campaign + daily (generated with compute())
    game_feel.dart              sound pool, music loop, haptics; silent until init()
    monetization/               ads, consent, purchase, verification (see MONETIZATION_PLAN)
  ui/
    theme.dart, palette.dart    colours, room styles, compartment patterns
    home_screen.dart            Continue card, Daily card, rooms
    room_screen.dart            the 20-box shelf of one room
    settings_screen.dart        sound, comfort, grown-up section, about
    grown_up_gate.dart          maths question before purchases and support contact
    widgets/                    Tuck, buttons, speech bubble, box thumbnails, save-retry notice
    puzzle/
      puzzle_screen.dart        layout, gestures, ghosts, coach, finish trigger
      puzzle_controller.dart    one box's session: undo, hints, notes, finishing
      geometry.dart             box geometry, tray flow layout, snapping
      piece_view.dart           an item: art + felt pad, springy motion, hit area
      painters.dart             box, tray mat, ghosts, pair threads, lid
      finish.dart               lid close, "Tucked!" stamp, result panel
      teach.dart                rule cards, out-of-hints sheet
```

## Data flow

```
campaign.json ──► Catalog ──► Level ──► PuzzleController ──► PuzzleScreen
                                 ▲             │  ▲                 │
daily.dart (compute) ────────────┘             │  └── gestures ─────┘
                                               ▼
                                        BoardState (rules)
                                               │
                                     Progress (save, drafts, hints)
```

- **One source of truth per box.** `BoardState` owns the grid. The controller
  wraps it with undo snapshots, hint state, Tuck's notes and the finish step.
  The screen only reads state and sends intents (place, turn, return, undo).
- **Drafts.** Every change queues a `BoardSnapshot` for that box, including
  tray-only rotations and optional `used_hint` attempt metadata. Old snapshots
  without this field still load, with `used_hint` defaulting to false.
  Completion is saved before removing its draft.
- **Hints off the UI thread.** `requestHint` runs the solver in `compute()`.
  On Android this is a background isolate; on the web it runs inline. Results
  are tied to the board revision: an intervening edit, undo or tip-out discards
  the result without spending a hint.

## The play screen

All pieces live in **one `Stack`** that covers both the box and the tray, so a
piece can glide anywhere. Each `PieceView` animates three values on its own:
centre (springy `easeOutBack`), square size (tray size → box size when lifted)
and quarter turns (always forwards, so a 3→0 turn spins the short way round).

- **Hit testing** uses only the item's own squares (plus a margin in the tray),
  so an L-shaped item never steals a touch from its neighbour.
- **Lift.** With touch, the item floats about 0.9 of a square above the
  finger so it is never hidden. A mouse drags it directly.
- **Snapping.** `snapAnchor` tries the nine anchors around the rounded drop
  position and keeps the nearest legal one within 0.72 of a square.
- **Ghosts.** Sage dashed outline where it will land; coral when it can't.
- **Tray.** Items keep the level's order and flow into centred rows. The tray
  square size is fitted once per box (and only shrinks if a turn needs room).
- **Tap-to-place** (setting): tap an item, then a square; a second tap turns.

## Finishing a box

`BoardState.complete` means all items are in and every pair touches. The
controller records the result with `Progress.recordTucked` (first time, Neat
star, hint earned, room opened, daily streak). The screen then plays a bounce
wave over the items, slides the lid down (wood *thock* and haptic), stamps
**Tucked!**, pops the Neat star and raises the result panel. Reduced motion
replaces movement with fades.

## Saving (SharedPreferences, prefix `tidy_tuck.`)

| Key | Meaning |
| --- | --- |
| `tucked`, `neat` | String lists of box ids (`kitchen-01`, `daily-2026-12-10`) |
| `daily` | Day keys with a finished Daily Tuck |
| `draft.<id>` | JSON snapshot of an unfinished box |
| `hints`, `toward_hint`, `topup_day`, `bonus_hints` | Hint economy |
| `last_level`, `teach` | Continue target, rule cards already shown |
| `sound`, `music`, `haptics`, `reduced_motion`, `tap_to_place` | Settings |
| `monetization.*` | Ad pacing state and verified purchase evidence |

Room ids, box numbers and these keys are a compatibility contract. Never
renumber shipped boxes; add new rooms after the existing eight.

Writes are serialized and coalesced by key. Both a rejected write and an
exception retain the pending operation for retry. `Progress` exposes
`saveFailed`, `hasPendingWrites`, `isSaving`, `flush()` and `retrySaves()`.
Home and Settings show a failure notice with a retry button. The puzzle's top
bar shows a persistent warning that opens the same retry controls, without
reducing the board's playable area. The warning remains until every queued
write succeeds; an open save dialog then confirms success. Gameplay
can continue in memory, but queued changes can be lost if the process exits
before a successful save. The queue is not cloud backup or a disk transaction.

## Accessibility

Every control and item is its own semantics node (`container: true`), for
example "Peeler, in the tray" and "The box, 4 by 3 squares, 5 empty". Labels
are the same on Android (TalkBack) and in the browser build. Text scales up to
1.3×. Colour is never the only cue: compartments have patterns and pairs have
hearts and threads.

## Tests

| Suite | What it proves |
| --- | --- |
| `test/game/engine_test.dart` | Shapes, rules, solver, generator, hints, daily |
| `test/ui/puzzle_controller_test.dart` | Placing, undo, tip-out, upright, pairs, hints; all 160 boxes solvable |
| `test/ui/layout_test.dart` | Every campaign tray fits a small phone; snapping; geometry |
| `test/services/progress_test.dart` | Hints, Neat stars, room unlocks, daily streak, drafts, start over |
| `test/widget/app_test.dart` | Home, the first box's rule card and accessible items, settings |
| `test/widget/review_regressions_test.dart` | Direct policy links, reduced-motion coach, all room rule cards on a narrow screen, save failure and durable retry on three screens, unchanged large-board bounds during save failure |
| `tools/test_release_config.py` | The release gate refuses unsafe build settings |
| `tools/android_smoke.py` | The signed APK on a dedicated emulator, played with real touches |
| `tools/android_ad_smoke.py` | The opt-in ad path with Google's sample ads |
