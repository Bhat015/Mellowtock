# Later-world browser captures

These PNGs show the actual Pocket Mayhem Flutter web preview, rendered in installed
Brave at a 390 × 844 logical viewport and a device scale factor of 2. Each image is
780 × 1688 pixels. They are browser screenshots, not Android device captures.
No image generation, compositing or retouching is used.

| Filename prefix | Campaign puzzle | Scene |
| --- | --- | --- |
| `world-factory` | 49 — Press before passing | Switch and retracting shutter |
| `world-clockwork` | 73 — A moving surface | Conveyor belt |
| `world-carnival` | 97 — Through the hoop | Bounce pad, fan and required hoop |
| `world-grand` | 121 — A familiar idea | Spring and switch-controlled fan |
| `world-finale` | 144 — Pocket Mayhem | Final three-part contraption |

Each capture has three states: `.png` shows the arrangement in planning mode,
`-running.png` shows a live simulation, and `-delivery.png` shows the actual win
screen. All five attempts reached their win screens through the normal physics
simulation. The gallery retains `world-factory-running.png`, `world-clockwork.png`,
`world-carnival.png` and `world-finale.png` in this directory. Other QA captures are
written to ignored `artifacts/world-captures/`, rather than adding every scene to
the repository. `world-capture.json` records browser version, build hash, viewport,
control actions, observed wins, file paths relative to the game directory, output
sizes and browser errors.

## Explicit capture fixture

Each puzzle uses a fresh, isolated browser context. To reach the later campaign
puzzle without replaying its predecessors, the capture script populates only
legacy completion records for the preceding campaign IDs in the web
SharedPreferences key `flutter.progress.v1`. Each record has `stars: 1`, with no
best time, Craft or Remix accomplishment. This legacy field represents a completed
delivery; it is not a visible timing-star reward in the current game. Sound and
music are disabled in the same isolated context.

This progression fixture unlocks the destination. It does not provide any draft
arrangement, simulate a purchase, award cosmetics, change a renderer or inject a
win. The script reads the authored solution catalog, opens **Continue tinkering**,
and uses the actual gadget, **Spot**, and rotation buttons to set that arrangement.
It then taps **Let it roll** and waits for **Delightfully delivered!**. Moving a
gadget onto an occupied socket uses the game's real swap behavior. Later-game
completion counts visible on win screens reflect the declared fixture and should
not be presented as a continuous recorded playthrough.

## Reproduce

From `games/pocket_mayhem`, with Flutter/Dart and an installed Chromium browser:

```sh
npm ci --prefix tools/browser
flutter build web --release
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/web
```

In a second terminal from the same game directory:

```sh
node tools/browser/capture_worlds.cjs
```

The script defaults to installed macOS Brave and `http://127.0.0.1:8765`.
`POCKET_MAYHEM_BROWSER` can specify another Chromium executable and
`POCKET_MAYHEM_PREVIEW_URL` can specify a different preview URL. Serve the local
`build/web` output so the recorded `main.dart.js` hash identifies the served build.
The script requires the current 144-puzzle catalog and uses the project-local
Playwright package; it does not install a separate browser.

These images confirm the displayed browser scenes and real-physics wins. They do
not establish native-device performance, real-store billing, ad delivery or iOS
compatibility.
