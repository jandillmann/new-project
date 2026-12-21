# @@NAME@@

@@ONE_PARAGRAPH: what it does, for whom, what it must never do.@@

Stack: @@STACK in one line@@. `docs/architecture.md` fixes the stack, the layout and the rules of every task. Read it before a change.

## Commands

Run `just` inside the dev shell (`direnv allow`, or `nix develop -c just …`). Entering the shell installs the git hooks. The plain shell has @@what it lacks, for example no `cc`@@.

- `just check` must pass before a change is done: @@what it runs@@.
- `just fmt` formats. Run it before `just check`, so the check does not fail on formatting.
- A recipe that wraps one command takes `*args` and passes them on as `"$@"` (`set positional-arguments`): `just test <filter>`, `just dev --host`.
<!-- VARIANT app -->
- `just dev` serves on port @@PORT@@. Ports @@PORTS OF OTHER PROJECTS@@ belong to other projects.
<!-- END VARIANT -->
- `just ci` runs `nix flake check`: the release build, the tests and the hooks in the sandbox. The CI runs it after a push.
- Flakes see only tracked files: `git add` a new file before `nix develop` or `nix flake check`.
- The hooks come from `checks.git-hooks` in `flake.nix`. `.pre-commit-config.yaml` is generated and gitignored. Change a hook in `flake.nix`.

## Commits

Commit on your own initiative. This overrides any global rule against commits by agents. @@PUSH_RULE: "Never push. The user pushes." or "The orchestrator pushes `main` after its review and a green `just check`, several finished issues at once, because each push starts a CI run. Then it looks at the CI run. Sub-agents do not push."@@
<!-- VARIANT branch: shared repo, sub-agents on issue branches -->
A sub-agent commits on the local branch of its issue (section Work), the orchestrator on `main`.
<!-- END VARIANT -->

- Commit early, commit often: the history shows how the work went, for example: add the type, then its validation, then the page that uses it. Each commit is one finished step that passes `just check`. Chain them: `just check && git commit …`.
- Do not rewrite or squash commits. Fix a mistake with a new commit.
- Conventional Commits, imperative, lowercase, no period, with a scope of the list below; a change of the whole repository (`ci`, `docs`, `build`) may go without one: `@@EXAMPLE, for example feat(api): list the open orders@@`. The `commit-msg` hook checks the form with convco.
- Types: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `build`, `ci`, `chore`. Scopes: @@SCOPES@@.
- `CHANGELOG.md` lists only `feat`, `fix`, `perf` and breaking changes (`cliff.toml`). A version without one lists all its commits. Give `feat` or `fix` to the commit that makes a change usable, and the types of the steps before it to those steps (`refactor`, `test`, `build`, …). Its subject says what changes for the user. Add `!` after the scope for a breaking change. Do not edit `CHANGELOG.md`.
- The body says why, if the subject does not. It names the reason for a new dependency.
- A revert adds the full hashes of the reverted commits to `.cliffignore`.
- Never use `--no-verify`. No attribution lines, no `Co-Authored-By:` trailers.
- `just release X.Y.Z` bumps the version, writes the changelog, commits and tags. A step with a `feat` bumps the minor version, a fix-only step the patch. Release when a theme is complete, not per issue.

## Work

The work is in the issues of `@@REPO@@` on @@FORGE@@: `@@ISSUE_LIST_COMMAND@@`.

- Read the body and all comments of an issue before you start, report on it, or brief a sub-agent: `@@ISSUE_VIEW_COMMAND@@`. The user adds requirements as comments.
- An issue title has the form of a commit subject.
<!-- VARIANT main -->
- Commits name their issue in the body: `Refs #<n>`, and `Closes #<n>` in the last commit.
<!-- VARIANT branch -->
- Each commit on the branch of an issue names it in the body: `Refs #<n>`.
- The merge commit of the branch has the issue title and number as its subject, and closes the issue: `git merge --no-ff -m "<issue title> (#<n>)" -m "Closes #<n>" <n>-<short-title>`. It is the line of the issue in `CHANGELOG.md`: `cliff.toml` skips commits with a `Refs` footer.
<!-- END VARIANT -->
- Issues with the label `proposal` are ideas. Work on one only after the user removed the label.
- When you need a key, a setting or a decision, comment on the issue and say so in your report.
- `@@FORGE_CLI@@` and `git` act as the user. Write issues, comments, commits and docs in @@DOCS_LANGUAGE@@ and as the user, in plain first-person sentences. Comments describe the result, not the state of a branch.
- One agent orchestrates: it writes the issues and briefs one sub-agent per issue. Read `docs/delegation.md` before you write an issue or a brief.
- This repository stands alone. Name no other project of the user in its files, commits or comments. Neighbour repositories, if any, are in `CLAUDE.local.md`.
<!-- VARIANT confidential: the project card names confidential material -->

## Confidentiality

- @@What must not go into this repository, for example original code or texts of a third party. Describe the behaviour in your own words.@@
- @@What must not go to an external service. Web lookups with general queries are fine.@@
<!-- END VARIANT -->

## Topics

The rules of each feature are in one file under `docs/`. Read the file of your topic before you start, and update it in the same commit as the code. Change this file only when a rule for every task changes. A table in a topic file that lists facts of the code (settings, metrics, routes) is generated by a test or compared with the code by one.

| Topic        | File                   | Read it before you change                     |
| ------------ | ---------------------- | --------------------------------------------- |
| Architecture | `docs/architecture.md` | the stack, the layout, a new crate or package |
| Delegation   | `docs/delegation.md`   | an issue or a brief                           |
<!-- VARIANT ui -->
| UI           | `docs/ui.md`           | a page or a component                         |
<!-- END VARIANT -->

## Docs

Every line of `CLAUDE.md` costs attention in every session. Keep it and the topic files short.

- Write the current state, not the history: no "before", no "since #12", no story of how a bug was found. The commits and the issues hold the history.
- A rule is one sentence, with its reason when the reason is not obvious. Do not repeat what the code or a test shows: no lists of functions, fields or files.
- Change a doc by replacing, not by appending: find the place where the fact belongs, rewrite it, and delete what the change made wrong.
- Limits: `CLAUDE.md` 16 KB, each file under `docs/` 24 KB. The hook `doc-size` refuses a commit over a limit. Then cut what the code shows, merge rules that repeat, or split the topic into two files.
<!-- VARIANT config: the project reads a configuration -->

## Configuration

- `@@config.example.toml or .env.example@@` lists every key with its default and one sentence. The table Configuration of `README.md` lists the same keys. A test compares both with the keys that the code reads.
- A new setting: its key with the default and the check in the code, its line in the example, its row in the README, in one commit.
- A secret is a key of its own, so that an environment variable can set it alone. No secret goes into the repository.
- A missing optional key turns its feature off and never stops the start. An invalid value stops the start with the name of the key.
<!-- END VARIANT -->

## How to add

`docs/recipes.md` has a recipe for each kind of thing that exists twice (a route, a service, a page, a test, a setting): the files to touch and the steps, in a few lines. Add a recipe when the second instance of a kind exists, and read it before you add a third. A recipe keeps the briefs short.

## Code

- Default to no comment. A comment or doc comment is one sentence.
- Tests never call a real network service or a paid API. They use fakes in the test process.
- Tests pass at any time of day, on any date, in summer time and under load. Take the time from an injected clock. A test that fails only under load or at some hours is a defect of the test.
- Every name in the code is English, whatever the language of the UI: routes and URL paths, query parameters, form fields, tables and columns, types, functions, variables, files and tests. Only the text that a user reads is in @@the language of the UI@@.
@@LANGUAGE RULES from reference/languages.md@@

## Tools

@@CODE-QUALITY TOOLS: the lines of reference/languages.md, section Code-quality tools, with the names of the skill and the language server plugin.@@
- Look up a library, framework or protocol in its current documentation (Context7) before you use it. Do not answer from memory.
- Work data (screenshots, logs, exports, helper scripts) goes to `@@WORK_DATA_DIR, for example ../<name>-work/@@`, never into the repo or `/tmp`.
