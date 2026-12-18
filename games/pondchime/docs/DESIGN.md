# Pondchime · why this game

**Decision, 18 December 2026.** A player sails Pip, a marigold-wearing
otter in a paper boat, between musical lily pads. Circle the gold fireflies
and come home. Pip sails the shape again, this time in time to the tune.
A different route composes a different song.

## Research that changed the design

Reviewed 18 December. These are directional signals. Play badges are
cumulative reach across versions. Displayed reviews are individual stories
and can vary by region and time.

| Observation | Consequence |
| --- | --- |
| [GameAnalytics 2026 mobile benchmarks](https://www.gameanalytics.com/reports/2026-mobile-pc-gaming-benchmarks) cover over 16,000 mobile games above a monthly activity threshold. Median sessions were about three minutes and median day-seven retention below 4% in 2025. | Make a complete reward possible in the first minute. Let people leave or string ponds together. These cross-genre numbers cannot predict this game's audience. |
| [Daneels and Maes, 2025](https://eludamos.org/index.php/eludamos/article/view/7938) surveyed 277 cozy players. Freedom of choice and escape were among their motives. [Ryan, Rigby and Przybylski, 2006](https://doi.org/10.1007/s11031-006-9051-8) link perceived competence and autonomy to enjoyment. | Make the smallest solution an extra challenge. A long personal melody is just as valid. Test discoverability with people, including families under suitable supervision, before treating this as evidence for ages 6+. |
| [Zen Koi](https://play.google.com/store/apps/details?id=air.com.landsharkgames.zenkoi.android) and [Harmony](https://play.google.com/store/apps/details?id=com.infinitygames.harmony) each show 5M+ downloads. One Harmony reviewer wanted a song to listen to after solving. [Looper](https://play.google.com/store/apps/details?id=com.kwalee.looper) shows 10M+ and emphasizes timing. | A playable reward after solving. No beat matching. On silent phones, the boat, activated pads and moving pulse tell the same story. |
| [Rytmos](https://play.google.com/store/apps/editorial?hl=en&id=mc_editorialevergreen_game_of_the_week_rytmos_fcp) already has musical path puzzles and collectible recordings. [Kinetic Lotus](https://play.google.com/store/apps/details?id=com.vikramshilasoftwares.kinetic_lotus) uses ripple chain reactions. | Test a different spatial question. Which living things should be inside a hand-shaped loop? Choose any first note, any orientation, and travel between pads across open water. Musical paths alone are familiar. |
| [Prune](https://play.google.com/store/apps/details?id=com.Polyculture.Prune) comments include gesture confusion. [Terrarium](https://play.google.com/store/apps/details?id=sk.phx.terrarium) and [Forest Island](https://play.google.com/store/apps/details?id=com.Nanali.ForestIsland) comments raise waiting and ad pressure. | Taps and drags, persistent partial routes, free help and no time gates. Keep the end performance entirely free from ads, even later. |

A limited name search found competing uses of LilyWake and Petalwake. An
exact Pondchime search returned no obvious competing game. Run store, legal
name and package checks again before investing in launch. No trademark,
availability, retention, revenue or medical claim follows from this research.

## Alternatives considered

| Idea | First gesture | Reason for repeat play | Main risk |
| --- | --- | --- | --- |
| Tiny 3D island post run | Steer and find a cabin | Explore new shores | Camera, navigation, terrain and asset work delay the test of fun. |
| Rain garden | Move a cloud over seedlings | Collect wildlife | Growth risks becoming passive. Generic watering alone offers few decisions. |
| **Pondchime** | Touch three pads and return | Find a smaller shape or a better sounding one and revisit the song | Enclosure can be unclear. Use visibly different silhouettes, specific feedback and free hints. |

The studio already has two puzzles. Here the player makes something worth
keeping. Reuse the proven Android workflow with Flutter layers, a top-down
painted surface and pure Dart geometry. A free camera would obscure the
inside/outside question. This choice keeps the download and controls small.

## First minute and long game

1. Start with a single light in a triangle. Touch a pad to hear one drop,
   then slide across others or tap individually. A line stays after lifting.
   Tap the first pad again to close after three distinct notes.
2. Light all fireflies inside one simple polygon. Touching an insect with the
   line does not count. Explain a missed light or crossed line and keep the
   editable route. No damage, clock, energy, lives or correctness by ear.
3. On success each pad blooms and Pip performs the loop. Keep the song in
   the Songbook. Remake it by playing the same pond again. Start elsewhere or
   reverse direction to change the phrasing. Offer a small pearl for a shortest
   solution. Never require the pearl for progression.
4. Four groups of nine ponds. Learn enclosure, then leave blue moths out,
   visit pink lotuses, and finally combine the rules. Unlock the next pond
   with any valid song. A daily variation of a familiar layout gives a
   low-cost reason to return. No missed-day penalty or false infinite claim.
5. Test a separate playful free-composition pond before expanding the catalog.
   The preview already joins saved tunes into a concert. If people enjoy
   listening more than solving, test letting them arrange its order. Keep early scope honest in the [log](STATUS.md).

## How to decide whether to continue

Before content expansion observe ten consenting adult volunteers with their
own sound settings. Hand them a clean build with no coaching. Record anonymous
counts and broad difficulty comments outside the app, with consent. Aim for
8/10 to close pond one within 60 seconds, 7/10 to choose a second pond and
5/10 to remix or reopen a song unprompted. Ask what a moth means, what they
would change about the melody and whether they felt pressure. Repeat with a
separate supervised family playtest using appropriate consent before launch.
Prioritize missed taps and unclear cues over adding more levels.

Invite a small opt-in seven-day diary without reminders, with the denominator
fixed at everyone who started. Track voluntary returns on days 1 and 7,
pond reached, remixes, comfort and reasons for leaving. Compare muted and
audible play. If nobody revisits a song, test whether the concert is easy to find
before adding more art. If looping gets tedious, vary rules before adding length. Small
samples guide iteration only. At scale review available aggregate Play
reports and stability by device. No in-game analytics or persistent player
IDs in v1. See the [future ad experiment](ADS.md).
