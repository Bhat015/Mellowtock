# Pocket Mayhem visual production

## Identity

A tactile miniature workshop: warm ivory paper, apricot wood, muted coral ramps,
seafoam mechanisms, and dark evergreen typography. The mascot is a small mint
creature with two short ears, a cream belly, and a delighted expression. Objects
must read instantly at phone size. Gameplay pieces have clean silhouettes; detail
and texture belong mostly to scenery. Fixed-view 2D keeps gestures predictable.

## First playable assets

- `assets/images/workshop_hero.png`: original generated menu/environment key art.
- `assets/images/app_icon.png`: generated character icon, using the hero as its
  character reference. Platform icon sizes are produced by flutter_launcher_icons.
- `lib/ui/contraption_painter.dart`: resolution-independent interactive scene,
  ramps, fans, springs, spout, biscuit, bowl, mascot, motion trails, impact sparks,
  and delivery confetti. The actual collision geometry controls the scene.
- `assets/fonts/Fredoka.ttf`: heading face; Google Fonts, SIL Open Font License.
- `assets/fonts/DMSans.ttf`: interface face; Google Fonts, SIL Open Font License.
- Font license files are distributed alongside the fonts.
- `assets/audio/*.wav`: original synthesized feedback created by
  `tools/generate_audio.py`, without third-party recordings.

## Generated hero provenance

Created on 2026-12-08 with the built-in imagegen tool, then copied into the
project. Original source is preserved in the Codex generated-images directory.
This key art is a visual reference and menu asset, not a gameplay screenshot.

Final prompt:

> Use case: stylized-concept. Asset type: actual main menu hero illustration for
> an original mobile physics puzzle game called Pocket Mayhem. Make a polished
> premium cozy tactile toy-world illustration, landscape 3:2 composition,
> absolutely no text or letters or interface. A tiny adorable mint-teal round
> creature with two short ears, dark small oval eyes, coral cheeks and little
> cream belly proudly stands beside a delightfully overcomplicated miniature
> biscuit delivery contraption: peach wooden curved ramp, brass marble, coral
> spoon catapult, tiny teal desk fan, and a cream bowl with a golden cookie.
> Warm ivory workshop, soft morning sunlight from upper left, beautiful tactile
> wood and ceramic, soft sculpted/clay shapes with painterly grain, sophisticated
> muted coral/apricot/seafoam palette with dark evergreen accents. Charming
> expressive character, handcrafted storybook toy-diorama aesthetic, crisp
> silhouettes, lush subtle shadows, editorial quality. All focal objects in
> middle and right with left third calmer negative space. Slightly elevated
> fixed view. Broad clean cream backdrop, no dense clutter, no photoreal humans,
> no logos, no watermark, no lettering. This is environment key art; playable
> objects will be separately animated.

## Original production direction

The first playable deliberately uses crisp illustrated mechanisms to validate
touch and physical cause/effect. Match their lighting/material finish to the key
art in the next art pass. Add separate world backdrops and animation atlases only
after each mechanism's hit geometry is stable. Marketing must use captured real
gameplay, and store screenshots must reflect the shipped build.

Motion should communicate force and state: spring compression, rotor speed,
contact sparks and a short victory celebration. Reduced motion suppresses
decorative animation while retaining essential simulation movement. Sound and
haptics can be disabled independently.

App-icon prompt (built-in imagegen, 2026-12-08):

> Use case: logo-brand. Create a square mobile game app icon for Pocket Mayhem
> using the same adorable mint-teal creature in this reference. Preserve its two
> short soft ears, small dark oval eyes, coral cheeks, cream belly, and tactile
> clay/storybook finish. Close-up front facing creature joyfully hugging one round
> golden biscuit. Large charming face and biscuit fill central 70 percent, short
> ears remain entirely visible with generous safe margin all around. Plain warm
> apricot background with gentle light, soft shadow and subtle texture. Excellent
> small-size silhouette, polished premium mobile game icon. No text, no letters,
> no UI, no rounded outer corners, no border; square full bleed image.

## Implemented expansion — 9 December 2026

`lib/ui/world_style.dart` draws six resolution-independent environments:
workshop sunlight and a pegboard, greenhouse glazing and leaves, toy factory
blocks, clockwork gears, rooftop bunting/clouds and a starry grand machine.
Low-contrast decoration stays visually separate from the collision props.
The same environment vocabulary appears on the world-selection postcards.

The board renderer now draws bounce pads, direction-marked conveyor belts,
lettered contact sensors, linked shutters, actual relay-delay progress and
checkpoint collection. Active state is read from the simulation, not an
independent decorative timer. Motion reduction freezes decorative scenery,
rotors and trails' decorative effects while retaining the biscuit's actual motion
and the mechanisms' essential state changes.

Nine earned biscuit styles change the biscuit tint and motion trail, with no
physics changes. `tools/generate_audio.py` also produces an original 32-second
music-box loop. Music, effects, haptics and reduced decorative motion have
independent settings; audio stops during pause/backgrounding and ad transitions.
Font licences are now accessible through the in-app Licences screen.

The 1024×500 feature graphic and 512×512 icon in `docs/store/` are rendered by
`tools/browser/create_store_assets.cjs` using existing key art and bundled fonts.
They are marketing illustration; actual gameplay remains separately captured.
Physical-device visual, auditory and performance checks remain release QA.
