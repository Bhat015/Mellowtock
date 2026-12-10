# Store listing (Google Play)

Ready-to-paste text and ready-to-upload art for the **ad-free 1.0** listing.
Follow [../PLAY_CONSOLE_HANDOFF.md](../PLAY_CONSOLE_HANDOFF.md) for where each goes.

| File | Use | Notes |
| --- | --- | --- |
| `title.txt` | App name | 30 / 30 characters |
| `short-description.txt` | Short description | 69 / 80 characters |
| `full-description-launch.txt` | Full description | About 1,750 / 4,000 characters. Says "no ads, no purchases" — change before 1.1. |
| `release-notes-launch.txt` | 1.0 release notes | Locale-tagged |
| `release-notes-ads-update.txt` | Draft notes for the 1.1 ads update | Tells players about ads and Remove Ads |
| `icon-512.png` | Hi-res icon | 512 × 512, from `assets/icon/icon_full.png` |
| `feature-graphic.png` | Feature graphic | 1024 × 500. **Designed art** made from game sprites and the real solved box lunch-11; not a screenshot |
| `screenshot-1-kitchen.png` … `screenshot-8-room.png` | Phone screenshots | 1080 × 1920. Each frames an **actual browser-preview capture** (see `../media/PROVENANCE.md`) with a headline |

Screenshot order tells the story: the core idea, the house of rooms, pairs,
odd shapes, compartments, the "Tucked!" moment, Daily Tuck, the shelf.

Regenerate the art (needs Node and Playwright with Chromium):

```sh
PLAYWRIGHT=/path/to/node_modules/playwright node tools/store/make_store_art.cjs
```

## Suggested tags and keywords

Puzzle, Casual, Relaxing, Logic, Offline. Words players search for that appear
naturally in the text: packing puzzle, organise, tidy, cosy, block puzzle,
satisfying, relaxing, family.

## Before a monetised update

Replace the last paragraph of the full description with "Free to play with
occasional ads. Remove ads with a single optional purchase.", tick "Contains
ads", list the in-app product, and redo the Data safety form
([MONETIZATION_PLAN.md §10](../MONETIZATION_PLAN.md)).
