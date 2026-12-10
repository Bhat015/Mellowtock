# Website asset provenance

All paths below are relative to the Mellowtock repository root. No new artwork
was generated for these website exports. Image processing only resizes and
compresses existing assets, preserving their composition and aspect ratio.

| Website file | Source | Type |
| --- | --- | --- |
| `workshop.webp` | `games/pocket_mayhem/assets/images/workshop_hero.png` | Existing generated menu key art; not a gameplay screenshot. |
| `mascot-icon.webp` | `games/pocket_mayhem/assets/images/app_icon.png` | Existing generated Pocket Mayhem character/app icon. |
| `home.webp` | `games/pocket_mayhem/docs/media/home.png` | Actual browser preview screenshot; the home UI includes generated key art. |
| `puzzle.webp` | `games/pocket_mayhem/docs/media/puzzle.png` | Actual browser preview screenshot of puzzle 2; also suitable as the video poster. |
| `delivery.webp` | `games/pocket_mayhem/docs/media/delivery.png` | Actual browser preview screenshot of puzzle 2's successful delivery. |
| `gameplay.mp4` | `games/pocket_mayhem/docs/media/gameplay.mp4` | Unmodified actual browser gameplay capture. |
| `tidy-tuck-icon.webp` | `games/tidy_tuck/assets/icon/icon_full.png` | Tidy Tuck app icon, drawn in code (`games/tidy_tuck/tools/art/icon.cjs`); not a screenshot. |
| `tidy-tuck-home.webp` | `games/tidy_tuck/docs/media/browser/home.png` | Actual Tidy Tuck browser preview screenshot (progress fixture). |
| `tidy-tuck-puzzle.webp` | `games/tidy_tuck/docs/media/browser/pairs.png` | Actual browser preview gameplay, Toy Chest box 7; also the video poster. |
| `tidy-tuck-tucked.webp` | `games/tidy_tuck/docs/media/browser/tucked.png` | Actual browser preview gameplay: Suitcase box 6 finished. |
| `tidy-tuck-gameplay.mp4` | `games/tidy_tuck/docs/media/gameplay.mp4` | Actual browser gameplay capture (Toy Chest box 6), 390 × 780, idle frames removed, silent. |
| `fonts/Fredoka.ttf` | `games/pocket_mayhem/assets/fonts/Fredoka.ttf` | Complete variable font, copied unchanged. |
| `fonts/DMSans.ttf` | `games/pocket_mayhem/assets/fonts/DMSans.ttf` | Complete variable font, copied unchanged. |

Both fonts use the SIL Open Font License 1.1. Their original copyright and
license texts are distributed beside them as `Fredoka-LICENSE.txt` and
`DMSans-LICENSE.txt`. No font subset or format conversion was performed.

Full artwork provenance: `games/pocket_mayhem/docs/ART_DIRECTION.md` and
`games/tidy_tuck/docs/ART_DIRECTION.md`. Tidy Tuck capture provenance:
`games/tidy_tuck/docs/media/PROVENANCE.md`.
Gameplay capture provenance: `games/pocket_mayhem/docs/media/PROVENANCE.md`.
The Pocket Mayhem gameplay video is a short silent H.264 capture at 390 × 844, showing
the tutorial's real delivery, puzzle 2's rotation control, and its real delivery.
It is browser footage, not native Android or iOS device footage. Exact duration
and scene timing are in the source game's `docs/media/capture.json`.

Rebuild these exports with installed `cwebp`:

```sh
bash apps/website/tools/prepare_assets.sh
```

The preparation script downloads nothing and writes only the named website
media/font exports under this directory.
