# Templates

Fill every `@@PLACEHOLDER@@`. Each `VARIANT <name>` block runs to the next `VARIANT` or `END VARIANT` marker: keep the blocks that the project card selects, delete the others, and delete the markers.

| Template | Target | When |
| --- | --- | --- |
| `common/editorconfig` | `.editorconfig` | always |
| `common/envrc` | `.envrc` | always |
| `common/gitignore` | `.gitignore` | always, plus the lines of the language |
| `common/cliff.toml` | `cliff.toml` | always |
| `common/cliffignore` | `.cliffignore` | always |
| `CLAUDE.md` | `CLAUDE.md` | always |
| `README.project.md` | `README.md` | always |
| `docs/delegation.md` | `docs/delegation.md` | always |
| `docs/architecture.md` | `docs/architecture.md` | always |
| `docs/ui.md` | `docs/ui.md` | a project with a UI |
| `rust/flake.nix` | `flake.nix` | Rust |
| `rust/justfile` | `justfile` | Rust |
| `rust/rust-toolchain.toml`, `rustfmt.toml`, `clippy.toml` | same name | Rust |
| `rust/Cargo.lints.toml` | merge into `Cargo.toml` | Rust |
| `rust/nix/package.nix` | `nix/package.nix` | Rust |
| `rust/nix/docker.nix` | `nix/docker.nix` | Rust with a docker image |
| `rust/renovate.json` | `renovate.json` | Rust |
| `node/flake.nix` | `flake.nix` | TypeScript |
| `node/justfile` | `justfile` | TypeScript |
| `node/renovate.json` | `renovate.json` | TypeScript; delete `postUpgradeTasks` without `nix/package.nix` |
| `node/nix/package.nix` | `nix/package.nix` | TypeScript with a Nix package or a NixOS module |
| `nix/module.nix`, `nix/vm-test.nix` | same name | a NixOS module |
| `ci/gitea/ci.yaml`, `release.yaml`, `renovate.yaml` | `.gitea/workflows/` | Gitea |
| `ci/github/ci.yml`, `release.yml`, `renovate.yml` | `.github/workflows/` | GitHub |
| `ci/gitlab/gitlab-ci.yml` | `.gitlab-ci.yml` | GitLab |
| `deploy/deploy.sh` | `deploy/<name>-deploy` | the variant `deploy` of the GitLab template |

Variants without a template file of their own:

- `app` (`CLAUDE.md`, `README.project.md`, `rust/justfile`): a program with `just dev`, not a library.
- `postgres` (`node/justfile`): write a `compose.yaml` with Postgres on a free port.
- `deploy` (`gitlab-ci.yml`): `publish-image` builds from a `Dockerfile`. For Rust, build the image with `nix build .#docker` instead.
- `playwright` (`node/flake.nix`): pin `@playwright/test` in `package.json` to `nix eval --raw --inputs-from . nixpkgs#playwright-driver.version`.

Placeholders that the project card does not name:

| Placeholder | Value |
| --- | --- |
| `@@RUST_VERSION@@`, `@@NODE_MAJOR@@`, `nodejs_26`, `pnpm_12` | the newest stable versions; Node.js and pnpm the same in the flake, `nix/package.nix` and the CI |
| `@@NIX_IMAGE_VERSION@@`, `@@GLAB_IMAGE_VERSION@@`, `@@DOCKER_VERSION@@` | the newest tags of the images, looked up on their registry |
| `@@RUNNER_LABEL@@` | the label of the Gitea runner with Nix, asked from the user |
| `@@FORGE_USER@@` | the user on the forge who reviews Renovate pull requests |
| `@@DATA_DIR_VARIABLE@@` | the environment variable from which the app reads its data directory |
| `@@IMAGE@@`, `@@SERVICE@@`, `@@DEPLOY_DIR@@` | the image name, the compose service and its directory on the host, asked from the user |

The flakes add the forge CLI to the dev shell: `tea` (Gitea), `glab` (GitLab) or `gh` (GitHub).
