# Tidy Tuck — Art direction

**Feeling:** a warm afternoon tidying a drawer. Soft, rounded, a little
squishy, never noisy. Every object should look good enough to pick up.

## Style: clay stickers on felt

- **Objects** are flat "clay sticker" illustrations: a darker outline of the
  same hue, a soft top-light gradient, one or two white highlights and a gentle
  drop shadow. Some have tiny kawaii faces (cookie, egg, rice ball, duck,
  strawberry, watermelon, cupcake) — never more than one face-object in three.
- **Footprints**: every item sits on a felt pad that covers exactly its
  squares, in the item's own tint, with a darker rim below. The pad is what
  makes a spoon readable as a 3-square piece.
- **Boxes** are real containers: a wooden drawer, a plastic pencil case, a
  coral lunchbox, a metal sewing tin, a yellow toy chest, a red toolbox, a
  lilac suitcase, a wicker picnic basket. Felt lining with stitched seams shows
  the grid without hard lines.
- **Rules are visible on the board**, never hidden: pins on glued items,
  arrow tags on "this way up" items, hearts and dotted threads for pairs,
  coloured *and patterned* felt for compartments (dots, stripes, checks, waves).

## Palette

| Role | Colour |
| --- | --- |
| Paper background | `#FBF4E6` with soft dot wallpaper |
| Ink / soft ink | `#3B2F2A` / `#6F6058` |
| Sage (primary buttons) | `#4E8463` |
| Coral (accents, stamp) | `#E9765E` |
| Butter (hints, stars) | `#F4C35E`, `#F2B83F` |
| Item tints | cream, peach, rose, butter, mint, sky, lilac, sand, coral, leaf |

Each room has its own background, felt, frame and accent (`lib/ui/palette.dart`).

## Type

- **Fredoka** (rounded display) for titles, buttons and the "Tucked!" stamp.
- **DM Sans** for body text and labels.
Both are bundled under the SIL Open Font License (`assets/fonts/*-LICENSE.txt`).

## Tuck the dormouse

The mascot peeks over the box, points when a hint is shown, cheers when a box
is tucked and sleeps on quiet screens (settings, out of hints). He is drawn in
the same clay style: sand-brown fur, cream belly, pink ears, big dark eyes.

## Motion

Springy, short and optional: lifts of 6%, `easeOutBack` snaps of about 300 ms,
a wiggle for "no", a bounce wave and lid close for the finish. Reduced motion
keeps every state change but swaps movement for fades.

## Sound

All sounds are synthesised in `tools/generate_audio.py` (standard library only,
no samples): wooden *thocks* sized by item, a felt swish for turns, a soft boop
for "no", a three-note marimba chime and lid thock for the finish, and a calm
32-second marimba loop in F major that loops without a seam.

## Where the art comes from

| Asset | Source |
| --- | --- |
| 87 item sprites (`assets/items/*.png`) | Written as SVG in `tools/art/items_*.js` with shared primitives in `kit.js`; rendered to PNG at 168 px per square by `render.cjs` (Playwright + Chromium) |
| Tuck (`assets/tuck/*.png`) | `tools/art/mascot.js` |
| App icon (`assets/icon/*.png`) | `tools/art/icon.cjs`: full icon, adaptive foreground and background; applied with `flutter_launcher_icons` |
| Feature graphic and store screenshots | `tools/store/make_store_art.cjs`, built from these sprites, a real campaign solution (lunch-11) and actual browser captures |

Everything is original to this project; no third-party art or sound is used.
To change an object, edit its function in `tools/art/items_*.js`, keep its
footprint in `tools/art/shapes.json` equal to `lib/game/items.dart`, and
re-render:

```sh
cd tools/art && PX=168 node render.cjs items_a,items_b,items_c
```
