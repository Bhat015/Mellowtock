# Tidy Tuck — Release acceptance record

## Review patch: 1.0.1+2, ad-free (11 December 2026)

The [source review](REVIEW_2026-12-11.md) corrected failed saves, stale hints,
hint-history/tray-rotation persistence, policy access, reduced motion and small
screen layouts. Stable puzzle IDs and existing preference keys remain unchanged.
The owner's earlier candidate is preserved under `build/releases/ad-free-v1/`.
Exact Play track/submission state is not confirmed; no new upload was made here.

| Field | Value |
| --- | --- |
| Package | `com.mellowtock.games.tidytuck` |
| Version | `1.0.1`, code `2` |
| Build | `bash tools/build_release.sh ad-free`, `2026-12-11T03:21:42.945235+00:00` |
| Configuration | `config/android.pending.json`, SHA-256 `f23e9dce3dbdb26df0a09e6e8fba02a4abcaaa2d85befb7609123e8c3d7cb31a`; ads and purchases disabled |
| AAB | `build/releases/ad-free/tidy-tuck-ad-free.aab`, 54,867,744 bytes, SHA-256 `c3d2bbb65fffa53682d19437dfb7fbf2fe843d9bc1c17ac5ec2a5c83dd5bef0c` |
| APK | `build/releases/ad-free/tidy-tuck-ad-free.apk`, 62,046,041 bytes, SHA-256 `e6a5ae24357cc3963c7d791681a01c3e500c1a7d872b7b2e139b48e1f0411e3c` |

Validation completed:

- Clean analyzer; **58 Flutter tests**, **18 Python release checks**.
- Source and actual merged manifest checks passed; minimum API 24, target 36,
  no AD_ID/AdServices permissions, backup disabled, existing upload signing.
- Signed AAB/APK; APK ZIP alignment; all 12 packaged 64-bit native libraries'
  ELF LOAD alignment is at least 16 KiB.
- **Direct upgrade:** ran the original +1 native smoke, completed box 1 and
  saved a partly packed box 2. Installed +2 with `adb install -r`, without
  clearing/uninstalling. The completed box and old-format draft survived, with
  the same occupancy and placed item; Android accepted the existing signer.
  Before/after screenshots were captured and the restored board was inspected.
  This is not a Play-distribution test. Old drafts cannot recover hint use that
  the old version never recorded.
- **Fresh +2 native run:** all nine smoke checks passed on
  `PocketMayhem_API36_16K`, API 36, 16,384-byte pages, serial `emulator-5580`:
  launch, rule card, tap-to-turn, actual touch dragging/lift/snap,
  background/resume, draft after process restart, completed box, next box and
  retained progress after restart. Home, rule card, restored board and completion
  screenshots were visually inspected.

Upgrade evidence is in ignored `artifacts/native-qa/v1-upgrade-baseline/` and
`artifacts/native-qa/v2-upgrade/`; fresh-run evidence is in
`artifacts/native-qa/ad-free-1.0.1+2/`. Physical-phone testing, Play installation
and human difficulty/performance assessment remain outstanding. Do not overwrite a submitted binary
or reuse an already uploaded version code for a different binary.

## Historical candidate: 1.0.0+1, ad-free (10 December 2026)

| Field | Value |
| --- | --- |
| Package | `com.mellowtock.games.tidytuck` |
| Version | 1.0.0, version code 1 |
| Build mode | `ad-free` (`config/android.pending.json`, SHA-256 `f23e9dce3dbdb26df0a09e6e8fba02a4abcaaa2d85befb7609123e8c3d7cb31a`) |
| Built | 2026-12-10 17:56 UTC on the owner's Mac (Flutter 3.41.4, JDK 17), `bash tools/build_release.sh ad-free` |
| AAB | `build/releases/ad-free-v1/tidy-tuck-ad-free.aab`, 54,855,076 bytes, SHA-256 `7c7cc9332ddf77abd115dbbb27652346f0cb2b69b08c811decdf98b3a7566731` |
| APK | `build/releases/ad-free-v1/tidy-tuck-ad-free.apk`, 62,046,033 bytes, SHA-256 `8378a12cefe454d51e19613eee253d491ebc259c38265962a281172fedd10694` |
| Upload certificate | `CN=Tidy Tuck Upload, OU=Mellowtock Games, C=IN`, SHA-256 `F5:92:38:20:C8:E5:D6:B7:CC:60:B1:A9:B6:A5:77:7B:FD:6D:B6:EC:45:D7:89:2C:6D:A3:C6:1E:A0:64:9E:AB` |

The build folder is ignored by Git; these hashes identify the exact files.

### Checks that passed

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test` | 38 passed (engine, controller incl. all 160 boxes solvable, tray layout, progress, widgets) |
| `tools/test_release_config.py` | 18 passed |
| Release gate, source and built manifest (`check_release_config.py --mode ad-free`) | Passed: package, namespace, MainActivity path, no debug signing, `allowBackup=false`, no `AD_ID`/AdServices permissions, target SDK 36, min SDK 24, AdMob app-ID placeholder wired |
| Bundle check (`check_android_bundle.py`) | Signed AAB; 12 native libraries with 64-bit ELF LOAD alignment ≥ 16 KiB; APK zip-aligned and signed with the upload key (not the debug key) |
| Device run (`tools/android_smoke.py`) on `PocketMayhem_API36_16K` (Android 16, API 36, 16 KB pages), `emulator-5554` | Passed: launch, rule card, tap to turn, touch drags with lift and snap, background/resume, draft restored after force-stop, box finished, next box, progress after restart. Screenshots in ignored `artifacts/native-qa/ad-free-1.0.0+1/` |

### Also tested (not the store candidate)

- **Ad-test build** (Google sample IDs, rewarded hints on), built 2026-12-10
  from the same code before two later UI-only changes (result-panel button
  widths, ad hook limited to *Next box* on campaign boxes, Tuck images
  pre-cached): `tools/android_ad_smoke.py` passed on the same emulator —
  three hints used, out-of-hints sheet, sample rewarded ad shown to the end,
  exactly +2 hints granted. An early close grants nothing.

### Outstanding / status boundaries

- Real phone run and Play-installed (internal track) run.
- The owner reports testing/review; exact Play Console state and uploaded version
  need confirmation before following [PLAY_CONSOLE_HANDOFF.md](PLAY_CONSOLE_HANDOFF.md).
- Any monetised build (needs AdMob app, product, deployed verifier).
