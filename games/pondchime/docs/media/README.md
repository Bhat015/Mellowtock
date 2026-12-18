# Gameplay captures · 18 December 2026

These files show actual interactions with the Pondchime development build.
The [marketing illustrations and prompts](../art/README.md) are separate.

## Android debug preview, 1080 × 1920

[Home](native-home.png) · [Drawing the first loop](native-path.png) ·
[First song](native-song.png)

Unedited Android screencaps from the dedicated API 36 emulator with 16 KiB
pages. They show the exact debug APK in the [work log](../STATUS.md),
with system bars. The APK was installed into a temporary read-only emulator
session. Two taps produced the unfinished path. A third tap and returning
to the first lily closed it. These RGBA development images are for project
documentation. Recapture from the final candidate for Play.

## Browser preview, 390 × 844

[Watch two songs with sound](pondchime.mp4) · [Dusk Bell](pond28.png) ·
[Last Light](last-song.png) · [Songbook](book.png)

Served the release-mode Flutter web preview on loopback. Playwright drove
ordinary controls in a clean Brave context. It tapped the catalog's stored
solutions consecutively through all 36 ponds, switched from Gentle to Lively
after the first song, checked the actual local record after every solve,
opened the concert and reloaded the page. No progress was injected.
The late puzzles and completed list are unedited browser screenshots.

For the clip, headless Chromium played the first two ponds from a clean
session with continuous mouse gestures. The second melody deliberately takes
the longer path. Captured DevTools screencast frames and recorded the
player's Web Audio output in the same run with a parallel recording bus.
Encoded the timestamped frames at 30 fps H.264 with AAC audio and a short
audio fade at the end. Checked the 16.3 second result with ffprobe, frame
samples and audio level inspection. No backing track or mock screens were
added. Browser capture latency and levels do not measure Android playback.
