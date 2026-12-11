# Forges

Each forge holds the repository, the issues and the CI. Its CLI goes into the dev shell (`@@FORGE_CLI@@` in the flake templates). Every command acts as the user. The CLIs change their flags: run `--help` before the first use of a command in a session.

## GitHub

CLI `gh`. Templates `templates/ci/github/` go to `.github/workflows/`.

- `ci.yml` runs `just check` and `nix flake check` in parallel on hosted runners. The `check` job caches the Cargo registry and `target` (Rust) or the pnpm store (TypeScript). `release.yml` creates the release with the section of the tag in `CHANGELOG.md`, without Nix. `renovate.yml` runs Renovate once a week from the dev shell.
- Before the first push, check the versions of the actions (`actions/checkout`, `cachix/install-nix-action`). Renovate keeps them current after that.
- The user sets up by hand: the secret `RENOVATE_TOKEN`, a fine-grained token of the repo with read and write access to contents, commit statuses, issues, pull requests and workflows, and read access to Dependabot alerts (Renovate docs, GitHub platform). The hosted Renovate app works too, but it does not run the `postUpgradeTasks` of `renovate.json`; a Rust toolchain bump then needs `nix flake update rust-overlay` by hand.

| Task | Command |
| --- | --- |
| Create the repo | `gh repo create <owner>/<name> --private --description "<one line>"` |
| Issue URL (`@@ISSUE_URL@@` in `cliff.toml`) | `https://github.com/<owner>/<name>/issues` |
| Label | `gh label create proposal --color c5def5 --description 'Idea; waits for release'` |
| List issues | `gh issue list` |
| Show an issue | `gh issue view <n> --comments` |
| Create an issue | `gh issue create --title '<title>' --body-file <file>` |
| Comment | `gh issue comment <n> --body-file <file>` |
| Close | `gh issue close <n>` |
| CI runs | `gh run list` |

## GitLab

CLI `glab`. Template `templates/ci/gitlab/gitlab-ci.yml`.

| Task | Command |
| --- | --- |
| Create the repo | `glab repo create <group>/<name> --private --description "<one line>"` |
| Issue URL (`@@ISSUE_URL@@` in `cliff.toml`) | `https://<host>/<group>/<name>/-/issues` |
| Label | `glab label create --name proposal --color '#c5def5' --description 'Idea; waits for release'` |
| List issues | `glab issue list` |
| Show an issue | `glab issue view <n> --comments` |
| Create an issue | `glab issue create --title '<title>' --description "$(cat <file>)"` |
| Comment | `glab issue note <n> --message "$(cat <file>)"` |
| Assign to the user | `glab issue update <n> --assignee @me` |
| Pipelines | `glab ci list` |

- The pipeline runs per push. `git push -o ci.skip` pushes a change of the docs without a pipeline.
- An issue closes through `Closes #<n>` when the commit reaches the default branch.
- The user sets up by hand: Renovate (the app, or a scheduled pipeline with `RENOVATE_TOKEN`), and for the deploy job the CI/CD variables `DEPLOY_HOST`, `DEPLOY_SSH_KEY` (type file), `DEPLOY_KNOWN_HOSTS`, `DEPLOY_URL`, plus a user `deploy` on the host whose key runs only `deploy/<name>-deploy` (forced command in `authorized_keys`).

## Gitea or Forgejo

CLI `tea` (Gitea; Forgejo has `fj` or works with `tea` too). Templates `templates/ci/gitea/` go to `.gitea/workflows/` (Forgejo also reads `.forgejo/workflows/`).

Add `--repo <owner>/<name> --login <login>` to each `tea` command when the current directory does not decide it. Record the full form in `CLAUDE.md`.

| Task | Command |
| --- | --- |
| Create the repo | `tea repos create --name <name> --private --description "<one line>"` |
| Issue URL (`@@ISSUE_URL@@` in `cliff.toml`) | `https://<host>/<owner>/<name>/issues` |
| Label | `tea labels create --name proposal --color '#c5def5' --description 'Idea; waits for release'` |
| List issues | `tea issues` |
| Show an issue | `tea issues <n> --comments` |
| Create an issue | `tea issues create --title '<title>' --description-file <file>` |
| Comment | `tea comment <n> "$(cat <file>)"` |
| Close | `tea issues close <n>` |
| CI runs | `tea actions runs list` |

- The workflows run on a runner with Nix installed. Its label goes into `runs-on:` (`@@RUNNER_LABEL@@`).
- `ci.yaml` runs `just check` and `nix flake check` in parallel. `release.yaml` creates the release with the git-cliff notes of the tag. `renovate.yaml` runs Renovate once a week from the dev shell.
- The user sets up by hand: Actions on for the repository, a runner with Nix, the secret `RENOVATE_TOKEN` (a token of a Renovate user with access to the repo). `GITEA_TOKEN` comes from Actions; the release job needs it to write releases.

## A NixOS deploy

The flake exports `nixosModules.default`. The host's own configuration takes the flake as an input, pinned to a release tag. Change that configuration only on the user's word, and leave its commit, push and deploy to the user.
