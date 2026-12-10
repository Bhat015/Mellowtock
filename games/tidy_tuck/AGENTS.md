# Tidy Tuck working context

Tidy Tuck is MellowtockGames' second game: a cosy packing puzzle for all ages,
including children (owner decision, 10 December 2026). The owner asked for a
production-ready Android game with full documentation, store presence and a
monetisation plan. The first public release is **ad-free with no purchases**;
ads and Remove Ads are built but switched off by build settings.

Read first: README.md, docs/IMPLEMENTATION_STATUS.md, docs/ARCHITECTURE.md,
then the root ../../AGENTS.md and ../../docs/PROJECT_HANDOFF.md.

## Rules for changes

- `lib/game/` stays pure Dart (no Flutter imports). Keep the solver, generator
  and hint code deterministic and covered by `test/game/engine_test.dart`.
- **Never renumber or regenerate shipped boxes.** Box ids (`kitchen-07`), room
  order and the SharedPreferences keys in docs/ARCHITECTURE.md are a save
  contract. Add content as new rooms after the existing eight.
- Item footprints in `lib/game/items.dart` must match `tools/art/shapes.json`
  and the sprite in `assets/items/<id>.png` (drawn at rotation 0, 168 px per
  square). Re-render art with `tools/art/render.cjs`, never by hand-editing PNGs.
- Every interactive widget needs its own semantics node (`container: true`)
  and a readable label. The Android smoke test finds things by these labels.
- Families safety: every player gets child-directed ad treatment; keep `AD_ID`
  and Privacy Sandbox permissions removed; no ads at launch or mid-puzzle;
  no analytics or tracking SDKs; purchases and external links behind the
  grown-up gate. Rewarded hints stay off until the 5-second rule is confirmed
  (docs/MONETIZATION_PLAN.md §4.3).

## Checks

```sh
flutter analyze
flutter test                                   # 38 tests on 10 December 2026
python3 -m unittest discover -s tools -p 'test_*.py'
bash tools/build_release.sh ad-free            # signed AAB + APK, release gate
python3 tools/android_smoke.py --apk build/releases/ad-free/tidy-tuck-ad-free.apk --reset
```

Use only the dedicated emulators named in `tools/android_smoke.py` and verify
the AVD name before `--reset`. The disk on the owner's Mac is nearly full:
reuse `PocketMayhem_API36_16K` rather than creating new AVDs, and flag any
large download first.

## Secrets

The upload key is `~/.mellowtock/signing/tidy-tuck-upload.jks` with
`android/key.properties` (ignored). Never print, commit or regenerate it once
the app is uploaded. It is separate from Pocket Mayhem's key. Public AdMob IDs
and package names are not secrets; `config/production.json` and
`config/android.billing-test.json` stay ignored anyway.
