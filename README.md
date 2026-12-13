# new-project

A Claude Code skill that starts a new project. It asks what you want to build, then creates a repository with this setup:

- A Nix flake with a pinned toolchain and a dev shell, entered through direnv.
- A justfile with `check`, `fmt`, `lint`, `test`, `ci`, `changelog` and `release`.
- Git hooks from git-hooks.nix, run by prek: formatters, file checks and Conventional Commits (convco).
- A changelog from the commits with git-cliff, and a release recipe that bumps, writes the changelog and tags.
- Renovate for the dependencies and the flake inputs.
- CI that runs `just check` and `nix flake check`, and creates a release with the changelog of the tag.
- A `CLAUDE.md`, topic files under `docs/`, and `docs/delegation.md`: the work runs through the issues of the forge. One orchestrator agent writes the issues and briefs one sub-agent per issue, then reviews the result.

Templates exist for Rust and TypeScript, and for GitHub, GitLab and Gitea or Forgejo. For other languages the skill builds the same setup from the Rust template.

## Install

In Claude Code:

```text
/plugin install new-project --marketplace jandillmann/new-project
```

On Claude Code before 2.1.275, add the marketplace first:

```text
/plugin marketplace add jandillmann/new-project
/plugin install new-project@jandillmann
```

Then run `/new-project:new-project`.

To work on the skill, add a local checkout as the marketplace: `/plugin marketplace add ./new-project`.

## Requirements

- Nix with flakes, and direnv.
- The CLI of your forge: `gh`, `glab` or `tea`. The dev shell of the new project brings it too.
- For a self-hosted Gitea or Forgejo: a runner with Nix installed.

## Layout

- `skills/new-project/SKILL.md`: the steps: interview, plan, forge, scaffold, first issues, handover.
- `skills/new-project/reference/`: forges, languages, UI, web app rules, optional service topics and known failures.
- `skills/new-project/templates/`: the files of the new repository. Its `README.md` maps each to its target path.
