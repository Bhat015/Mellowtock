# Tidy Tuck — Game design

Owner: Ganesh (MellowtockGames). Started 10 December 2026.
Status: the design this implementation follows. [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md)
records what is actually built and verified; this file explains intent.

> **Tuck every little thing into its perfect place.**

## 1. The game in one paragraph

A little box is open. Beside it, a tray of everyday things: spoons, pencils, socks,
cookies, buttons. Every item covers a few squares of the box, like a block puzzle
piece, but it looks and feels like a real object. Drag things in, tap to turn
them, and when the very last thing slides into the very last gap, everything
settles, the lid closes with a soft *thock*, and Tuck the dormouse stamps it
**Tucked!** One box takes one to three minutes. There are no timers, no lives,
and no way to "lose": only a box that is not tidy yet.

## 2. Why it can stand out in a crowded market

Research for this game ([decision record](../../../docs/DECISIONS.md)) found two
neighbouring crowds: block-fit puzzles (huge, but abstract and repetitive) and
"tidy/organise ASMR" apps (charming, but mostly shallow mini-games with weak
puzzles, heavy ads and copy-paste store pages). Tidy Tuck is deliberately the
overlap nobody does well:

| Pillar | What players feel | How the build delivers it |
| --- | --- | --- |
| **A real puzzle** | "I had to think, and then it clicked." | Every box is an exact-fit packing puzzle checked by a solver; difficulty is measured, not guessed. |
| **Things, not blocks** | "Aww, a tiny lunchbox." | 87 drawn objects. Each sits on a soft felt "footprint" that shows exactly which squares it covers. |
| **Tactile feel** | "It feels nice to touch." | Lift, wobble, magnetic ghost preview, springy snap, pitch-varied foley, haptics, satisfying lid close. |
| **Kind to people** | "It never nags me." | No timers, no lives, free hints that refill, ads only at natural breaks and never in the first boxes. |
| **Made for everyone** | "My kid and I both play it." | Large targets, readable shapes, colour plus pattern, reduced motion, tap-to-place alternative. |

Non-goals: no energy system, no loot boxes, no fake "99% fail" ads, no
manipulative purchase prompts, no chat or accounts, no data collection.

## 3. Core rules

1. Each **box** is a grid with a shaped outline. Some squares may be blocked
   (built-in dividers, a stuck jar).
2. Each **item** covers a fixed shape of squares (1 to 6). Items may be turned
   in 90° steps. Mirror flips are never needed or allowed.
3. Items may not overlap, leave the box, or cover blocked squares.
4. A box is **Tucked** when every item is inside. Levels are exact fits, so a
   tucked box has no empty squares.
5. Extra rules arrive room by room (section 5) and are always visible on the board.

Moves are free and unlimited. Undo and "tip everything back out" are always
available. The solver guarantees every shipped box has at least one solution;
many have several, and any valid arrangement counts.

## 4. Controls and feel

| Action | Gesture | Feedback |
| --- | --- | --- |
| Pick up | Touch and drag an item | Lifts 6%, shadow deepens, item floats about one square above the finger so it is never hidden. |
| Aim | Keep dragging over the box | A ghost shows exactly where it will land: sage when it fits, soft coral outline when it does not. |
| Place | Release | Springs into place, wood/felt *thock* (pitch by item size), light haptic. Invalid drops glide back to the tray. |
| Turn | Tap an item (tray or box) | 90° springy turn. If it would hit something in the box, it wiggles and pops back to the tray. "This way up" items wiggle and stay. |
| Remove | Drag an item out of the box | Returns to its tray slot. |
| Undo | Undo button | Reverses the last move or turn. |
| Tip out | Tip-out button (confirm) | Everything slides back to the tray. |
| Hint | Bulb button | Tuck points and a dotted outline shows where one item belongs. |
| Tap-to-place (setting) | Tap item, then tap the box | For players who find dragging hard. Tap the ghost again to confirm. |

Feel standards (tested on small phones):
- Every touch target is at least 48 dp; the smallest square on the biggest box is still about 40 dp.
- Snapping uses the nearest anchor within half a square, so slightly sloppy drops still land where intended.
- Animations are 120-280 ms with springy ease; nothing blocks input longer than the finish sequence.
- Reduced motion removes wobble, confetti and lid swing (the lid fades) but keeps every state change.

## 5. Rooms and rules

The campaign is 8 **rooms** of 20 boxes (160 boxes). Each room is a place in a
cosy house with its own palette, objects and one new idea. The next room opens
after 14 boxes in the previous one, so one tricky box never blocks progress.

| # | Room | New idea | Example objects |
| --- | --- | --- | --- |
| 1 | Kitchen Drawer | Fit and turn | spoon, fork, knife, whisk, rolling pin, cookie |
| 2 | Pencil Case | Fixed things (glued-in items and dividers) | pencil, crayon, eraser, ruler, set square, sticky notes |
| 3 | Lunchbox | "This way up" items that cannot turn | sandwich, juice box, apple, banana, carrot, cupcake |
| 4 | Sewing Tin | Odd-shaped boxes (round tins, hearts, notches) | button, spool, scissors, thimble, tape measure, yarn |
| 5 | Toy Chest | Pairs: matching items must touch | blocks, toy car, duck pair, train, rocket, yo-yo |
| 6 | Toolbox | Compartments: items go in their colour of felt | hammer, wrench, screwdriver, magnet, nut, bolt |
| 7 | Suitcase | All of the above, together | socks pair, shirt, jeans, sunglasses, book, towel |
| 8 | Picnic Basket | Grand finale boxes | watermelon, baguette, thermos, strawberries, blanket |

Rule details:
- **Fixed things**: drawn with a pin/glue dot and no footprint glow; cannot be picked up.
- **This way up**: a small ↑ tag; tapping wiggles; the tray shows it already upright.
- **Odd shapes**: the outline is drawn as the box itself, never as invisible walls.
- **Pairs**: both items share a motif and a dotted thread; when they touch, a tiny
  heart pops. A full box with an untouched pair says "These two like to sit together."
- **Compartments**: felt is tinted and patterned (dots, stripes, checks) and the item
  carries the same colour and pattern on its footprint. Colour is never the only cue.

## 6. Difficulty

The generator measures each candidate with the solver: item count, box size, how
many valid solutions exist, and how many search steps the solver needed with the
same "fill the first gap" strategy a person uses. Each room has a curve:

- Boxes 1-3: teaching boxes with 3-5 items and an obvious first move.
- Boxes 4-14: a rising wave, with an easier "breather" every fifth box.
- Boxes 15-20: harder boxes (up to 12-14 items, few solutions).

The daily box ("Daily Tuck") is generated from the date and sits mid-curve.
Exact numbers live in the generator ([LEVEL_GENERATION.md](LEVEL_GENERATION.md)).

## 7. Progression and the shelf

- Completing a box files it on the room's **shelf**: a labelled, closed box. Rooms
  fill visibly, which is the main sense of progress.
- **Neat** (a small star) is earned for tucking a box without a hint. It is optional
  and never required to progress.
- Finishing all 20 boxes in a room shows a "room done" note and a full shelf.
  (Room postcards and tray styles were considered and are not part of 1.0.)
- **Daily Tuck**: one box per day, a gentle streak count that never punishes a
  missed day, and a seven-day archive.

## 8. Hints

- Players hold up to 5 hint tokens. A new player starts with 3.
- +1 token for every 3 boxes tucked, and the balance tops back up to 3 every day.
- Optional (ads builds only, **off** until Families' 5-second rule is confirmed):
  watch a short, clearly labelled video for +2 hints.
- Remove Ads also adds 15 hints once.
- A hint never fills the box for you; it shows one correct spot at a time.

## 9. Screens

1. **Home**: Tuck asleep in a drawer, Continue (next box), Daily Tuck card,
   rooms list with shelf progress, settings.
2. **Room**: 20 boxes on shelves (locked, open, tucked, neat).
3. **Puzzle**: room and box name, hint bulb with count, the box, Tuck peeking,
   the tray, undo and tip out.
4. **Tucked!**: the lid closes, stamp, Neat star if earned, Next / Shelf.
5. **Settings**: sound, music, vibration, reduced motion, tap-to-place,
   Remove Ads and Restore purchases (behind a grown-up check, ads builds only),
   privacy choices, privacy policy, terms, support, licences.

## 10. Audio and haptics

Original, synthesised in-repo (`tools/generate_audio.py`): soft wood and felt
foley for pick, drop, turn and return; a three-note chime and lid *thock* for
the finish; a slow marimba and music-box loop. Music, effects and vibration have
separate switches. No sound carries required information.

## 11. Accessibility checklist

- Portrait, one-handed, no timing or speed requirements.
- 48 dp minimum targets; shape outlines plus patterns for every rule.
- Tap-to-place mode; undo always available; reduced motion; system text scaling up to 1.3× without clipping.
- Semantics labels for buttons, rooms, boxes and item names (for example "Spoon, in tray").

## 12. Audience and safety

All ages, including children (owner decision, 10 December 2026). The first
release has no ads or purchases and does not ask for an age. Any future ads
release needs the mixed-audience age screening required by Google's Families
policy, while retaining child-directed requests and no personalised advertising
for every player. No accounts, active analytics, chat or user content. Future
purchases sit behind a grown-up check; Privacy policy and Terms open directly.
See [MONETIZATION_PLAN.md](MONETIZATION_PLAN.md).

## 13. Definition of done for 1.0

- 160 campaign boxes, each validated by the solver; Daily Tuck works offline.
- Every rule taught with an interactive first box.
- All objects drawn, consistent and readable at the smallest supported size.
- Analyzer clean; unit, generator and widget tests pass; release build signed.
- Emulator acceptance of the exact release APK; real screenshots for the store.
- Store listing, privacy policy, data safety answers and Play Console handoff ready.
