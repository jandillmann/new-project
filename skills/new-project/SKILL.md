---
name: new-project
description: Start a new project with a reproducible setup (Nix flake, direnv, just, prek hooks, Conventional Commits, git-cliff, Renovate, CI) and an issue-driven way of work in which one orchestrator agent briefs one sub-agent per issue. Interviews the user, then scaffolds the repo.
disable-model-invocation: true
---

# New project

Build a new repository with a fixed setup and a fixed way of work. The stack is open. The way of work: the user writes requirements into issues, one orchestrator agent (the session) plans, decides and reviews, and one sub-agent at a time implements one issue.

This skill sets up the repository, the forge and the first issues. It builds no feature: after the handover, one sub-agent per issue does the work, as `docs/delegation.md` describes.

Work through the steps in order. Each step ends on its criterion. Talk to the user in the language they write in.

## 1. Interview

Ask in chat first, as free text:

- Name of the project, and one paragraph: what it does, for whom, what it must never do.
- The first milestone: what must work at the end of it.
- What exists already: specs, designs, data, neighbour repos (read-only or not), a domain the user knows better than you.
- What is confidential: code, texts or data that must not go into the repository or to an external service.

Then ask with `AskUserQuestion`, at most four questions per call. Put the recommended option first. Skip a question the answers above already settle.

1. **Kind**: web app, backend service or API, CLI or library, mobile or desktop app, game.
2. **Forge**: GitHub, GitLab, or a self-hosted Gitea or Forgejo with Actions. Ask for the host, the owner or group, and whether the repo is private. The forge also holds the issues. `reference/forges.md` lists what each one needs.
3. **Language**: Rust or TypeScript (both have templates), or another (see `reference/languages.md`).
4. **Framework**: offer what fits kind and language. `reference/languages.md` has notes on some.
5. **Data**: none, SQLite, Postgres, files.
6. **Services** (only for an app or a service; each is optional): operations of a service that runs somewhere, metrics, paid APIs or an LLM that it calls, an API or MCP endpoint for other programs. Each one that the user picks gets a topic file from `reference/services.md`.
7. **UI**: read `reference/ui.md` first and ask its questions. The design proposal with two or three variants as screenshots is the first issue (step 5).
8. **Deploy**: docker image on a host (compose, a reverse proxy), deploy job in CI (only the GitLab template has one), NixOS module, a package registry, not yet.
9. **Access** (web app, backend): who may use it, and how they log in: only local or VPN, its own login, single sign-on at the reverse proxy (for example Authelia, oauth2-proxy), tokens for an API. A route that a machine calls (API, webhook, MCP) needs its own token when the proxy asks for a login. Ask also whether one group of people uses it, or several groups whose data must stay apart (tenants): tenants change every table, so they come at the start (`reference/web.md`, section Tenants). `reference/web.md` has the rules for a web app; they hold for each answer.
10. **Work mode**:
   - Commits: agents commit on `main` (suits a repo with one person), or each sub-agent works on the local branch `<n>-<short-title>` and the orchestrator merges it with `--no-ff` and the issue title as the merge subject (suits a shared repo; the changelog gets one line per issue).
   - Push: the orchestrator pushes after review and a green check, or only the user pushes.
   - Models: the orchestrator needs judgement for decisions and reviews, the sub-agent strong coding. Propose the strongest model of the session for the orchestrator with effort `high`, and the strongest coding model for the sub-agents with effort `xhigh`, or `high` for a simple issue such as a text or new pictures. As of this writing: Fable as orchestrator, Opus as sub-agent. Write the model aliases (`fable`, `opus`), not version IDs, so a new version of a model needs no change.
   - Language of docs, commits and issues: English (default) or another. Names in the code are always English (`templates/CLAUDE.md`, section Code).

11. **Code quality**: per language, a guideline skill and a language server plugin (`reference/languages.md`, section Code-quality tools). Propose the ones listed there, or search for a maintained skill of the language and show its source and license. The user installs them; the project's `CLAUDE.md` names them.

Also settle, with a default you state: the local path, the repo path on the forge, the commit scopes (one per crate, package or feature area), the dev server port (check that it is free), where the user opens the dev server (on the same machine, or from another device over the local network or a VPN, with the host names), and a directory for work data next to the repo.

**Done when** the user confirmed a project card in chat that lists every answer above.

## 2. Plan

Show the user:

- The files you will create (from `templates/`), the adaptations per file, and each deviation from the templates with its reason.
- The issues of the first milestone in their order (step 5).

The scaffold has no feature. It has the skeleton of the framework, the template files, and what `just check` and `nix flake check` need: for a service also a health route, and for a NixOS module its VM test. Each page, route, model or command beyond that is an issue.

**Done when** the user said go.

## 3. The forge

1. Ask before you create the repository on the forge. Then create it with the CLI of `reference/forges.md`. When it exists already, check that it is empty, and use it.
2. Create the label `proposal` (an idea; no agent works on it before the user removes the label).

When the user wants no forge yet, do steps 4 and 6, and give them the texts of the issues of step 5 to post later.

**Done when** the repository and the label exist, or the user declined.

## 4. Scaffold

Commit each part on `main` as soon as it is complete and its check passes, with the hooks. The history shows how the setup grew. Push only after the user's word in the current message.

`reference/gotchas.md` has known failures of this setup. Read it before you write the flake, the justfile or the CI files. `templates/README.md` maps each template to its target path. Fill every `@@PLACEHOLDER@@`, and delete each variant block that the project card rules out.

1. Create the directory, run `git init -b main`, and add the repository of step 3 as `origin` when it exists.
2. Write the flake, the justfile, the toolchain files of the language (`rust-toolchain.toml`, `rustfmt.toml`, …), `.envrc`, `.gitignore`, `.editorconfig`, `cliff.toml` and `.cliffignore`. Run `git add -A` (a flake sees only tracked files), `direnv allow` and `nix develop -c true`, which installs the hooks. Commit: `build(nix): add the dev shell and the git hooks`.
3. Generate the skeleton with the tool of the framework (`cargo new`, `pnpm create`, …). Look up the current command and versions in the current documentation (Context7 or the official docs) before you run it. Pin the newest stable versions. Set what `reference/languages.md` lists for the framework. Create the lock file inside the dev shell (`nix develop -c cargo generate-lockfile`, `nix develop -c pnpm install`): the recipes run with `--locked` or `--frozen-lockfile`. Add one real test, for example of the health route: a test runner without a test fails `just check`. Run `nix develop -c just fmt` and `nix develop -c just check`. Commit: `build: add the <framework> skeleton`.
4. Write `nix/package.nix`: always for Rust, whose flake checks the release build, and for TypeScript when the project card ships a Nix package or a NixOS module. For a module also write `nix/module.nix` and `nix/vm-test.nix`, and keep the variant `nixos-module` of the flake. Start the built package once and load a page and an asset. Run `nix flake check`. Commit: `build(nix): package the app`.
5. Write the CI files and `renovate.json`. Run `nix flake check`. Commit: `ci: add the pipelines and renovate`.
6. Write `CLAUDE.md`, `README.md`, `docs/delegation.md`, `docs/architecture.md` and, for a UI, `docs/ui.md` from their templates, with the facts of the project card. `docs/architecture.md` fixes the stack, the directory layout and the rules every task follows. For a web app, its section Rules takes the rules of `reference/web.md`, adapted to the framework. Add the topic files of the services of the project card (`reference/services.md`). Commit: `docs: add the agent instructions and the architecture`. Write the neighbour repositories (path, read-only or not, what to read there) into `CLAUDE.local.md`, which is gitignored: their paths belong to the machine, not to the repository.

**Done when** `just check` and `nix flake check` pass, each part is committed, and `git status` is clean. Report what each run printed at its end.

## 5. Issues of the first milestone

Write the issues as `templates/docs/delegation.md` (section "The issue") describes: the title is the subject of the commit that closes the issue, one issue is one change for one sub-agent, the body names the check. Name in each issue the issue that comes before it. The forge CLI posts under the user's name, so write as the user.

- For a project with a UI, the first issue is the design proposal (`reference/ui.md`, section Design proposal), for example `docs(ui): choose the look of the app`. The next issue builds the shell of the app in the chosen look.
- For a project with data and a UI, an early issue adds `just seed` (demo data of invented people and places; a second run changes nothing) and `just screenshots [names]` (the pictures of `docs/screenshots/`, from the demo data on a fixed date).
- For a web app, an issue before the first page builds the rules of `reference/web.md` with their tests, for example `feat(auth): guard every route and refuse writes from other sites`.
- Ideas beyond the first milestone get the label `proposal`.

Do not start the work on an issue in this step.

**Done when** each point of the first milestone is in exactly one issue, and the user saw the list with the numbers.

## 6. Handover

Tell the user, as a short list:

- What they must set up by hand: the secrets of the CI and the runner (`reference/forges.md`), the Renovate token or app, deploy variables, API keys (outside the repo, mode 600).
- How to start the work: open a session in the repo, and name the issue ("work on #1"). The orchestrator reads `docs/delegation.md` and briefs one sub-agent. When the user wants to go on in this session, read the new `CLAUDE.md` and `docs/delegation.md` first, and work as they describe.
- What you could not verify.

**Done when** the user has the list.
