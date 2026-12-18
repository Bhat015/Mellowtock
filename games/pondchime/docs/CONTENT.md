# Ponds and songs

The [catalog](../lib/ponds.dart) stores 36 fixed ponds. Each entry contains
positions in whole percentages of board width and height, one sound index
per lily, the insects, any required lotus stops and one shortest route.
The first three pads in First Ripple play D4, F♯4 and A4 in that order.
Changing the start or reversing the trip changes the phrasing. In Reed Tip,
following lilies 1, 2, 3 and returning works, and adding lily 4 before
returning creates a longer song. See the [score and audio files](art/AUDIO.md).

| Ponds | New decision | Shortest routes | Winning shapes |
| --- | --- | --- | --- |
| 01–09 | Enclose all the gold fireflies. | 3–5 stops | 53 |
| 10–18 | Leave blue moths outside. A bend can carve out space for one. | 3–5 stops | 53 |
| 19–27 | Visit every pink lotus. Moths sit out this chapter. | 3–6 stops | 81 |
| 28–36 | Visit the lotuses and leave moths outside in the same trip. | 3–6 stops | 48 |

The [rules](../lib/game.dart) close the route implicitly. A save contains
each visited pad index once. A draft may be empty. A closed loop needs
at least three distinct pads, with no crossings, skipped pad centers or
insects on the boundary. A lotus inside a loop still needs a visit. The
optional pearl uses the shortest possible length.
Keep the stored order even when two songs trace the same shape.

Hints suggest closing when possible. If the chosen stops fit the stored
shortest route in either direction, the next lily follows it. Otherwise
the hint searches for a shortest way to finish the player's own route.
It tries increasing lengths and skips crossed trails and branches that
run out of space for lotuses. At most seven unvisited pads remain after
the first choice. Undo is needed only if no continuation exists.

## Daily variation

The UTC date determines the daily ID, for example `daily-2026-12-18`.
Let `n` be whole days since 1970-01-01 UTC. Pond number
`4 + (13 × n mod 33)` skips the opening tutorials. The four cases for
`n mod 4` keep the orientation, mirror left to right, mirror top to
bottom or turn the board halfway around. The same transform applies to all
insects and pads. The note index becomes `7 − index`. The geometry cycle
contains 132 variations of 33 campaign puzzles. The rules and par of the
source puzzle stay the same.

## Evidence from 18 December 2026

During authoring, a search varied pad and insect positions against chapter
rules, target route lengths and clearances. The selected coordinates and
melodies live in source. The game only searches on demand for hints.
The [audit](../tools/audit.dart) enumerated every cycle of three or more
different pads, keeping one starting point and one direction per shape.
For each candidate it compared the game's crossing and ray tests against
independent parametric intersection and winding-angle checks.

- All **37,254** campaign candidates agreed. **235** winning shapes span
  the 36 ponds. The table counts shapes once per pond. A starting point
  or direction change can yield several songs from one shape.
- All 36 shortest lengths matched the stored hints. **34** ponds permit
  longer solutions. First Ripple and Hush have only three-stop wins.
  On each applicable pond at least one otherwise valid route failed the
  moth rule, and likewise for the lotus rule.
- The first audit of possible starting lilies exposed dead ends on ponds
  14, 18 and 35. Moving moths on the first two and revising Quiet Chorus
  made every first lily a valid start. Reed Tip can start at the fourth
  lily and still earn a pearl.
- All 14 [game tests](../test/game_test.dart) passed, including the next
  hint on every winnable campaign prefix and each stored solution in both
  directions from every start across the full daily cycle. They also cover
  invalid saves at the route level,
  concavity, boundary contacts, closure crossings and UTC rollover.
- At a board aspect ratio of 0.84, the tests require at least 24% of board
  width between pad centers and 16% from insects to other targets. Every
  possible leg clears insects by 5% and other pad centers by 7% or more.
  The supplied hints clear other pad centers by at least 11%. Actual finger
  accuracy and visual clarity on devices still need [playtesting](DESIGN.md).

Run from the game folder after `flutter pub get`.

```sh
dart run tools/audit.dart
flutter test test/game_test.dart
flutter analyze
```

Keep released pond IDs, pad order, positions, note assignments and daily
rules stable. A change that invalidates a stored route or changes its tune
needs an explicit save migration and upgrade check. Recheck each published
pond when changing the evaluator, even when the hint still works.
