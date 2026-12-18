# Pondchime working notes

Read [README](README.md), [the studio handoff](../../docs/PROJECT_HANDOFF.md)
and [root rules](../../AGENTS.md). Start with a clean inventory of changes.
Update the dated progress log in docs/STATUS.md as each step lands.

- This is a new offline single-player game. First public version has no ads,
  purchases, account, analytics, consent or ad SDK. Keep the later plan separate.
- Keep gameplay and validation pure Dart. Preserve published pond IDs, note
  assignments, rules and saved songs. Check both muted and audible play.
- Assets belong here, including licenses. Label generated art separately from
  gameplay and browser separately from native. Keep keys outside the repository.
- Use Flutter 3.41.4 and a process-local JDK 17. Work from this folder. Run
  flutter analyze and flutter test for changes. Check narrow layouts and
  persistence. Avoid device resets and store or infrastructure changes.
