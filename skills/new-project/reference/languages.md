# Languages

Every stack gets the same contract: a flake with a pinned toolchain and the prek hooks, a justfile with `check`, `fmt`, `lint`, `test`, `ci`, `changelog` and `release` (a recipe that wraps one command passes its arguments on), and a Renovate manager for its lock file.

## Rust

Templates: `templates/rust/`.

- Toolchain from `rust-toolchain.toml` through rust-overlay. Pin the newest stable version.
- Lints: `templates/rust/Cargo.lints.toml` (pedantic, no `unwrap` outside tests, `#[expect(…, reason = "…")]` instead of a bare `#[allow]`).
- Rules for `CLAUDE.md`, section Code:
  - No `unwrap` outside tests. `expect` only for a broken invariant; the message names it.
  - Suppress a lint only with `#[expect(clippy::…, reason = "…")]`.
  - No `as` for numeric conversion: `From`, `TryFrom`.
  - Make invalid states unrepresentable. A type with an invariant has no public fields; its constructor returns `Result` or `Option`; it deserializes through `#[serde(try_from = "…")]`.
  - A domain core has no I/O, no clock and no global state.
  - Before a new crate, check https://blessed.rs/crates.
- Framework notes:
  - A framework with its own CLI (formatter, dev server, asset bundler): package the CLI in `nix/<cli>.nix` at the version of the crate, and disable the crate in Renovate so that crate and CLI move together.
  - axum for an API server.
  - topcoat (server-rendered web apps): its `llms.txt` describes the API (https://github.com/tokio-rs/topcoat/blob/main/llms.txt). `CLAUDE.md`, section Tools, says to read it before code that uses topcoat, at the tag of the pinned version (`https://raw.githubusercontent.com/tokio-rs/topcoat/v<version>/llms.txt`), and each brief of such an issue names it. `just fmt` and `just check` also run `topcoat fmt` and `topcoat fmt --check`. The same holds for any framework with an `llms.txt`.
- Ship as a Nix package (`nix/package.nix`), a docker image from Nix (`nix/docker.nix`), or a NixOS module (`reference/services.md`, Operations).

## TypeScript

Templates: `templates/node/`.

- Node.js and pnpm from nixpkgs in the flake (`nodejs_<major>`, `pnpm_<major>`). `packageManager` in `package.json` names the same pnpm.
- `package.json` scripts that the justfile calls: `format`, `lint` (Prettier check and ESLint), `check` (type check), `test` (Vitest), `test:e2e` (Playwright), `dev`.
- TypeScript strict. A schema library (zod or similar) at every boundary.
- Prettier formats through the hook `prettier-pnpm` of the flake, so the hook uses the plugins of `package.json`.
- A stack that works with this setup: SvelteKit (adapter-node), Tailwind CSS, Drizzle ORM with Postgres. Each test file gets its own database. Postgres for development runs from `compose.yaml` on a free port.
- Vite: `server.allowedHosts` lists the host names from which the user opens the dev server (the name of the machine, the domain of the VPN), never `true`. `just dev --host` serves it to the network.
- Vite: `just check`, `just e2e` and a build leave a running `just dev` alone. Vitest and the dev server of the e2e tests get their own output directory (SvelteKit: `outDir` per mode) and their own `cacheDir`. `server.watch.ignored` holds the build directory. The dev server of the e2e tests runs with `--bypass-lock`, because Vite allows one dev server per project.
- Components, two ways (`reference/ui.md`):
  - A headless library (Bits UI for Svelte) with styles of the project.
  - shadcn-svelte: its CLI (`pnpm dlx shadcn-svelte@latest init`, then `add <component>`) copies styled components built on Bits UI into `src/lib/components/ui/` and writes the theme as CSS variables. Renovate does not update the copied components; `shadcn-svelte update` does, and its diff needs a review like own code. For React, the same is shadcn/ui.
- Ship as a docker image from a `Dockerfile`, built in CI on a tag.
- Playwright: keep the variant `playwright` of the flake. It takes the browsers, WebKit included, from nixpkgs, so `@playwright/test` keeps the version of nixpkgs and Renovate leaves it alone.
- Ship as a Nix package: `templates/node/nix/package.nix`. `just pnpm-hash` writes the hash of the dependencies after each change of `pnpm-lock.yaml`, and Renovate runs it as a `postUpgradeTask`. A server that reads its assets relative to the working directory needs `--chdir` in the wrapper.

## Code-quality tools

Two tools per language make the code of the agents better:

- A **guideline skill**: rules for idiomatic, safe and fast code that the agent loads before it writes or reviews code. Every brief names it.
- A **language server plugin**: diagnostics after each edit, and navigation and renames by symbol instead of by text.

| Language | Guideline skill | Language server plugin (`claude-plugins-official`) |
| --- | --- | --- |
| Rust | `rust-skills` (https://github.com/leonardomso/rust-skills, MIT) | `rust-analyzer-lsp` |
| TypeScript, JavaScript | search (for web projects: `modern-web-guidance` of `claude-plugins-official`) | `typescript-lsp` |
| Python | search | `pyright-lsp` |
| Go | search | `gopls-lsp` |
| Kotlin, Java | search | `kotlin-lsp`, `jdtls-lsp` |
| Swift | search | `swift-lsp` |
| C, C++ | search | `clangd-lsp` |
| C#, PHP, Ruby, Lua | search | `csharp-lsp`, `php-lsp`, `ruby-lsp`, `lua-lsp` |

"search" means: look for a maintained skill of the language (the plugin marketplaces, GitHub). Show the user its source, its license and its last update. Propose it only when its rules are concrete (each with a reason and an example), not general advice.

Rules for the `CLAUDE.md` of the project, section Tools:

- Load the guideline skill before you write or review code. When one of its rules conflicts with `docs/architecture.md`, follow `docs/architecture.md`.
- After an edit, read the diagnostics of the language server for the file. Before a change is done, read the diagnostics of the workspace.
- Navigate and rename with the language server. The language server can run outside the dev shell with another toolchain: `just lint` decides.

## Another language

No template. Build the same contract from the Rust template:

1. Pin the toolchain in the flake: from a version file of the language when an overlay reads it, else a nixpkgs attribute with the major version.
2. Add the formatter of the language as a prek hook (git-hooks.nix lists the built-in hooks).
3. Write `check` as format check, linter with warnings as errors, tests, `prek run --all-files`.
4. Set the release recipe to write the version where the language keeps it.
5. Check that Renovate has a manager for the lock file. Add `postUpgradeTasks` when a pin in the flake must follow.

Look up each tool in its current documentation first. Examples: Python with uv and ruff, Go with gofumpt and golangci-lint, Flutter or Kotlin for a mobile app. A mobile app needs its SDK in the dev shell and a device or emulator; ask the user which before you scaffold.
