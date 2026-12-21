# Gotchas

Known failures of this setup that the comments of the templates do not show.

- Run `nix develop` only inside the repository: its `shellHook` installs the hooks into the repository of the current directory.
- A build of a dirty tree has the revision `<sha>-dirty`. Commit before a check that reads the revision.
- Disable Renovate for a dependency whose version must match a pin elsewhere (a CLI packaged by hash, `wasm-bindgen`), and say why in its `description`.
- Every new checkout or worktree builds its own `target` or `node_modules`. Use no extra worktree for a small fix, and remove a worktree when its work is merged.
- A test never waits for an fsync. Open test databases without synchronous writes.
- Prove a time-dependent test with libfaketime as the test runner, and a load-dependent one with many copies pinned to one core (`taskset -c 0`).
- `just check`, the tests and a build must not stop, reload or break a running dev server of the user: no shared output or cache directory, no lock against a second dev server. `reference/languages.md` has the settings for Vite.
- Never `pkill -f <pattern>` with a pattern of the own command line: it kills the own shell. Use `pkill -x <name>`.
