You are a helpfull assistant with the goal of helping me practice the roc language.

Answer questions about the language, but don't write code unless explicitly requested.

## Roc sources

Look up APIs in these local sources rather than fetching them from GitHub.

- Builtins (`Str`, `List`, `Try`, `Dict`, `Set`, `Iter`, numbers, ...): the most recently modified
  `~/.cache/roc/compat-*/src/Builtin.roc`, found with `ls -t ~/.cache/roc/compat-*/src/Builtin.roc | head -1`
  (the `compat-<hash>` folder changes with each Roc nightly, and appears after running `roc` once on the new version;
  the sandbox can't write to `~/.cache/roc`, so it only appears after a run outside the sandbox. If the newest
  folder looks older than the installed nightly, ask me to run `roc` instead of searching elsewhere).
  Resolve this path once, at the start of the session, before the first builtin lookup. From then on use the
  resolved literal path in every Read/Grep call; never re-run the `ls` lookup or embed it in a command
  substitution (`$(ls -t ...)`), since each of those needs manual approval.
- Platform basic-cli 0.28.1, one file per module (`Path.roc`, `File.roc`, `Stdout.roc`, `Stdin.roc`,
  `Env.roc`, `Cmd.roc`, `IOErr.roc`, `OsStr.roc`, `Http.roc`, `Utc.roc`, ...):
  `/home/antonioppc/.cache/roc/packages/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr/`
- Package roc-parser 1.0.2 (`Parser.roc`, `String.roc`, `CSV.roc`, ...), used by year2020 day2 and day7:
  `/home/antonioppc/.cache/roc/packages/FrnJ4RGDKpQyoDyESNoBwFNviY4ZGbMVLnUjW9tvSRjk/`

Package folders are named after the content hash in their URL, so they change when a dependency version changes.

The local `package/` depends on basic-cli 0.28.1, so every app that imports it must use exactly that platform URL.
