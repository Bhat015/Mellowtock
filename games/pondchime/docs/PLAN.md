# From idea to Play

**Plan established 18 December 2026**. [Progress and evidence](STATUS.md)
is the chronological record. Keep unmet criteria here until checked.

| Order | Deliverable | How to move on |
| --- | --- | --- |
| 1 | [Research, choice and playtest design](DESIGN.md) | Explain one gesture, one reward, how a return differs, and the riskiest assumption. |
| 2 | [Art and sound kit](art/README.md) | Inspect the portrait crop, silhouette, icon, feature art and overlapping WAVs. Keep prompt and license records. |
| 3 | Prototype | Run one real loop, failure correction, tap and drag, beat playback, mute, reduced motion, save and reopen. Use a local debug Android ID, no commercial SDKs. |
| 4 | Campaign and replay | Exercise every pond and hint in tests. Check the first rule change, last pond, date rollover, short route reward, songbook and persistence. Separate layout variation from new rules. |
| 5 | Feel and accessibility | Inspect browser and Android art, sound latency, semantics, smallest handset through tablet, background transitions, save failures and offline launch. Run the human tests in the design. Iterate or cut weak mechanics. |
| 6 | Content lock and v1 | Decide on free composition, expand only after testing, freeze stable IDs. Proofread, review translations with native speakers, add direct policy access and support, complete third-party notices. Validate the exact release, performance and save compatibility. |
| 7 | [Listing and media](store/README.md) | Confirm name, country scope, content rating, disclosures, live studio policy and support. Capture final native gameplay and compare all copy to the build. |
| 8 | [Release and deployment](RELEASE.md) | Register separately, secure a dedicated upload key, sign and audit, test internal install and upgrades, review pre-launch reports and required testing. Record actual track and hash. Submit only in a release task. Verify public Install before linking. |
| 9 | Maintenance | Triage crashes, stuck ponds and feedback before expanding. Preserve previous artifacts and make fixes as forward updates. Test the next songbook schema on real old saves. |
| 10 | [Optional later ads](ADS.md) | Separate commercial build, re-audit disclosures, verify family protections, pacing and rollback before deciding whether to expand. |

## Implementation boundaries

- Static background, dynamic vector insects and lilies, a transparent moving
  character and layered ripples. Avoid per-frame asset decoding. Use one
  beat clock for the visual and audio sequence, drop overdue beats on resume.
- A pure-Dart polygon evaluator is the authority for moves, completion,
  content validation and recovered songs. Keep the saved order of the notes.
  Shortest-route fixtures double as hints. Validate independent of the UI.
- Bundle everything needed for ordinary play. Persist a versioned local
  snapshot of completed routes, best scores, active drafts and preferences.
  Serialize writes, surface errors and protect unknown future data.
- Prefer an explicit game action for help, reset and navigation. Avoid
  overlapping gestures or relying on color, hearing, device tilt or timing.
- Keep native builds reproducible with local JDK 17 and per-game Android
  settings. No changes to other games' artifacts, devices or credentials.
