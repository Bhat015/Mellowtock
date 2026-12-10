# Tidy Tuck — Release acceptance record

## Candidate: 1.0.0+1, ad-free (10 December 2026)

| Field | Value |
| --- | --- |
| Package | `com.mellowtock.games.tidytuck` |
| Version | 1.0.0, version code 1 |
| Build mode | `ad-free` (`config/android.pending.json`, SHA-256 `f23e9dce3dbdb26df0a09e6e8fba02a4abcaaa2d85befb7609123e8c3d7cb31a`) |
| Built | 2026-12-10 17:56 UTC on the owner's Mac (Flutter 3.41.4, JDK 17), `bash tools/build_release.sh ad-free` |
| AAB | `build/releases/ad-free/tidy-tuck-ad-free.aab`, 54,855,076 bytes, SHA-256 `7c7cc9332ddf77abd115dbbb27652346f0cb2b69b08c811decdf98b3a7566731` |
| APK | `build/releases/ad-free/tidy-tuck-ad-free.apk`, 62,046,033 bytes, SHA-256 `8378a12cefe454d51e19613eee253d491ebc259c38265962a281172fedd10694` |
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

### Not yet done

- Real phone run and Play-installed (internal track) run.
- Play Console app creation, listing, content rating, target audience, Data
  safety and upload ([PLAY_CONSOLE_HANDOFF.md](PLAY_CONSOLE_HANDOFF.md)).
- Any monetised build (needs AdMob app, product, deployed verifier).
