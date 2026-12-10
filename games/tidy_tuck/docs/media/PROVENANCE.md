# Media provenance

All images and video here are **actual gameplay** of Tidy Tuck's Flutter code,
captured on 10 December 2026.

| File | How it was captured |
| --- | --- |
| `browser/*.png` | Release **browser build** (`flutter build web --release`) in headless Chromium, 390 × 780 CSS px at 2.6×, driven through the game's accessibility labels with real mouse drags. Later rooms were opened by seeding saved progress (a documented fixture), never by drawing fake states. |
| `gameplay.mp4`, `gameplay.gif` | The same browser build, Toy Chest box 6 played with real drags and taps. Identical frames (waiting between automated moves) were removed with `mpdecimate`; nothing else was edited. Silent. |
| `../../artifacts/native-qa/…` (ignored) | Android release APK on the `PocketMayhem_API36_16K` emulator, from `tools/android_smoke.py`. |

Browser captures are not Android device footage. The store screenshots in
`../store/` frame these browser captures with a headline; the feature graphic
is designed art built from the game's own sprites and a real solved box.
