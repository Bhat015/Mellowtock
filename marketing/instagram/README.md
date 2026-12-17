# @mellowtockgames: Instagram launch kit for Pocket Mayhem

The [One biscuit. One job. campaign](ad/ONE_BISCUIT_CAMPAIGN.md) includes a new 15-second recording from the live Android release, an Instagram cover, posting copy, and setup instructions for Instagram Reels and Google Play install ads on YouTube.

Everything here is meant to be posted **after the Play listing is approved and public**: every call-to-action says "Free on Google Play".

| Folder | What's inside |
| --- | --- |
| `profile/` | Profile picture (studio mark plus a mascot alternative), the two pinned "about us" posts, and the bio, links and pinned-post captions in `bio-and-links.txt` |
| `reels/` | Four 9:16 reels (1080×1920, 30 fps, AAC audio, loudness about -16 LUFS), each with a cover image |
| `ad/` | A 17-second 9:16 ad for Reels and Stories placements |
| `posts/` | Two 4:5 carousels (1080×1350): the six-worlds tour (7 slides) and the final-puzzle challenge (3 slides) |
| `_source/` | Capture and edit scripts, kept so the reels can be re-rendered (for example with a new handle or new copy) |

## Suggested first week

| Day | Post | File |
| --- | --- | --- |
| 1 | Profile picture, bio, links. Post both pinned images and pin them. | `profile/` |
| 1 | Reel: six worlds tour | `reels/04-six-worlds-tour.mp4` |
| 2 | Reel: spot the wrong piece | `reels/01-spot-the-wrong-piece.mp4` |
| 3 | Carousel: six worlds | `posts/six-worlds-carousel-1…7.png` |
| 4 | Reel: A or B? Reply to guesses in the comments the next day. | `reels/02-a-or-b-challenge.mp4` |
| 5 | Carousel: can you solve the final puzzle? | `posts/final-puzzle-carousel-1…3.png` |
| 6 | Reel: attempt 4… finally | `reels/03-attempt-4-finally.mp4` |
| 7+ | Start the ad, or boost whichever reel did best | `ad/pocket-mayhem-ad-17s-9x16.mp4` |

When uploading a reel, choose "Add from camera roll" for the cover and pick the matching `0X-cover.png`.

## Captions

**Reel 01: Spot the wrong piece**
> Only ONE piece is wrong… did you spot it before the biscuit rolled? 👀🍪
> Ramp, spring or fan? Tell us where you looked first 👇
> Pocket Mayhem: 144 cosy contraption puzzles. Free on Google Play, link in bio.
> #pocketmayhem #puzzlegame #brainteaser #physicspuzzle #cozygames #mobilegames #androidgames #familygames #indiegame #madeinindia

**Reel 02: A or B?**
> A or B? 🤔 Which way should the fan point to send the biscuit through the hoop?
> Drop your guess before the reveal 👇
> Free on Google Play, link in bio.
> #pocketmayhem #puzzlechallenge #aorb #physicspuzzle #cozygames #androidgames #kidsgames #familygames #indiegame

**Reel 03: Attempt 4… finally**
> Me vs. one biscuit 🍪 Attempt 4 is always the one.
> No timers, no lives to lose. Just tweak and try again.
> This is puzzle 144 of 144 in Pocket Mayhem. Free on Google Play, link in bio.
> #pocketmayhem #relatable #puzzlegame #physicsgame #cozygames #androidgames #indiegame #gamedev

**Reel 04: Six worlds**
> 6 worlds. 144 tiny machines. 1 very determined biscuit 🍪
> Biscuit Workshop → Glasshouse Gardens → Toybox Factory → Clockwork Loft → Rooftop Carnival → Grand Contraption.
> Which world would you visit first? 👇
> #pocketmayhem #cozygames #puzzlegame #satisfying #androidgames #familygames #indiegame #madeinindia

**Carousel: Six worlds**
> Take the tour 🧭 From a cosy biscuit workshop to the Grand Contraption, every world adds a new toy to tinker with: fans, bounce pads, switches, shutters and conveyor belts.
> 144 puzzles, free hints and no timers. Free on Google Play, link in bio.
> #pocketmayhem #cozygames #puzzlegame #androidgames #familygames #indiegame

**Carousel: Final puzzle**
> Puzzle 144 is the grand finale 🎉 Can you work out where the ramp, spring and fan go? Have a think, then swipe for the answer.
> #pocketmayhem #puzzlechallenge #brainteaser #cozygames #androidgames #indiegame

## Running the ad

* **When:** only once the Play listing is public. Before that, an install ad has nowhere to send people.
* **How:** in Meta Ads Manager, use an app-promotion campaign with the Play Store link, or boost a reel that links to the Play listing.
* **Placements:** Reels and Stories. The file is 9:16.
* **Primary text:** Can you fix this tiny machine? 🍪 Move a ramp, tilt a fan, press Let it roll. 144 cosy physics puzzles for the whole family. No timers, no lives to lose.
* **Headline:** Pocket Mayhem: free on Google Play
* **Who to target:** adults, such as parents and casual puzzle fans. Don't aim ads at children.
* **Budget:** start small, keep the reel with the best hold rate, and retire the rest.

### Keep copy true to the game

* Ads are planned for a later update, so none of this copy says "No ads". Don't add it unless you decide to keep the game ad-free for good.
* "No timers", "No lives to lose", "Free hints", "144 puzzles", "6 worlds" and "Ages 6+" all match the current build.

## Where the footage comes from

All gameplay is real Pocket Mayhem physics, recorded from your existing Flutter web build (`games/pocket_mayhem/build/web`):

* **How it was recorded:** headless Chrome in a 390×844 phone viewport at 3× pixel density. Time was stepped frame by frame at 30 fps so the recording plays smoothly.
* **How later levels were opened:** the same progress-unlock fixture as `tools/browser/capture_worlds.cjs`, which only marks earlier puzzles complete.
* **How the pieces were set:** arrangements, misses and wins come from the game's own buttons (piece, Spot, Rotate, Let it roll, Tweak & try again). No win, arrangement or frame was injected or drawn.
* **What was added in the edit:**
  * the boards were cropped and enlarged;
  * the "Let it roll", "A little adjustment?" and "Delightfully delivered!" pop-ups are crops of the game's own UI from the same frames;
  * text, tap ripples, the A/B magnifiers and the end card are overlays.
* **Audio:** the game's own original music-box loop and sound effects.
* **Studio art:** the workshop illustration in the pinned post and the mascot icon are your existing key art, not gameplay.
