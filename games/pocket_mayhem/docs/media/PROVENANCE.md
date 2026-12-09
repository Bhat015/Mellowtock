# README media

These are captures of the actual Pocket Mayhem Flutter web preview in installed
Brave, using a 390 × 844 logical viewport. They are browser captures, not footage
from an Android or iOS device.

| File | Content |
| --- | --- |
| `home.png` | Fresh workshop home, before any progress has been saved. |
| `puzzle.png` | Puzzle 2, “The other way,” after using its rotate control. |
| `delivery.png` | Puzzle 2's actual physics win and three-star result. |
| `gameplay.gif` | The complete short capture, compressed for inline GitHub display. |
| `gameplay.mp4` | The same sequence as silent H.264 video. |
| `capture.json` | Capture dimensions, scene timings, errors, and output sizes. |

The clip starts on the home screen, opens the authored tutorial, launches the
biscuit, waits for an actual delivery, opens puzzle 2, rotates the ramp through
the visible control, then launches and waits for its actual delivery. It uses a
fresh browser context and real touch inputs. The script never injects progress,
placements, a success flag, or renderer output. There are no generated gameplay
frames, reconstructed game states, captions, or added effects.

The home screen contains the game's shipped generated workshop key art. That
illustration is part of the real home UI; it does not depict the implemented
physics board. See [Art direction](../ART_DIRECTION.md) for asset provenance.

PNG screenshots are 780 × 1688 pixels. The MP4 is 390 × 844 at 25 fps; the GIF
is 330 pixels wide at 12 fps. Chromium supplies actual frames and timestamps;
system FFmpeg preserves their timing while resizing and compressing. Startup
loading and browser shutdown are outside the recording. Audio is not captured.

## Reproduce

From `games/pocket_mayhem`, with the optimized web build running locally:

```sh
flutter build web --release
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/web
```

In a second terminal, from the same directory:

```sh
npm --prefix tools/browser ci
node tools/browser/capture_readme.cjs
```

The script uses project-local Playwright and installed Brave plus FFmpeg; it
does not download a browser or encoder. For another machine, configure
`POCKET_MAYHEM_BROWSER` to an installed Chromium executable,
`POCKET_MAYHEM_FFMPEG` to FFmpeg, and optionally
`POCKET_MAYHEM_PREVIEW_URL` to another running preview. Captures overwrite only
the five named media outputs and `capture.json`. Intermediate frames are placed
in a temporary directory and removed after capture.

The checked capture reached both actual win screens without browser errors.
Screenshots and sampled exported-video frames were visually inspected for
legible controls, correct order, the visible biscuit trajectory, and result UI.
This media check does not establish native device performance or store readiness.
