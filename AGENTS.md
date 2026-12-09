# Mellowtock Games monorepo

This repository contains independent games published under Mellowtock Games.
Each game lives at `games/<game_slug>/` with its own dependencies, build tools,
tests, README and detailed instructions. Keep one Git repository at this root;
do not create nested repositories or submodules for games.

## Current game

Read `games/pocket_mayhem/AGENTS.md`, its README and implementation status before
changing Pocket Mayhem. It has 24 playable puzzles; 144 puzzles across six
worlds remain the production target. Never report planned features as shipped.

Run game commands from that game's directory:

```sh
cd games/pocket_mayhem
flutter pub get
flutter analyze
flutter test
python3 tools/test_release_config.py
```

Pocket Mayhem targets Android first, with iOS validation still pending. Use its
JDK 17 Android helper on the current development Mac instead of changing global
SDK configuration. Keep per-game lockfiles. Introduce shared packages only when
there is an actual shared implementation, not speculative abstractions.

## Documentation and publication

Keep the root game catalog and each game's README consistent. Use repository-
relative links, committed media under each game's `docs/media/`, and actual
gameplay captures for screenshots or clips. Label generated key art separately.
Do not link ignored local APKs/build directories as if GitHub hosts them.

The public GitHub destination is `https://github.com/Bhat015/Mellowtock`.
The user explicitly authorized this monorepo migration, README/media updates,
commits and push while they create the developer account. Account setup does not
block this repository work. The next gameplay milestone follows account setup.

Domain/account creation is not confirmed complete. Treat Mellowtock Games as the
selected publisher brand, not as a registered legal company. Preserve licensing
for bundled third-party assets; publishing source does not authorize choosing an
open-source license on the owner's behalf.

Never commit signing keys, passwords, purchase receipts, account-verification
documents or service-account credentials. Production ads/purchases remain gated
on the documented real-store and server verification requirements.
