# Delegation

One agent orchestrates the work on this repository. It writes the issues, and it briefs one sub-agent per issue. This page has the form of an issue, the form of a brief, and the steps before and after a sub-agent.

## Roles

- The orchestrator runs on the model of the session: @@ORCHESTRATOR_MODEL@@ with the effort @@ORCHESTRATOR_EFFORT@@ (`/model`). It reads the code, writes the issues, makes the decisions, writes the briefs and reviews the result.
- A sub-agent runs on @@SUBAGENT_MODEL@@ with the effort @@SUBAGENT_EFFORT@@, or @@SUBAGENT_EFFORT_SIMPLE@@ for a simple issue such as a text or new pictures (`Agent` tool with `model: "@@SUBAGENT_MODEL@@"` and `effort`). It implements one issue, or a small group of issues that change the same code.
- The orchestrator starts a sub-agent only when the user names the issue and gives the command, or released a queue of issues for a run without the user.
- One sub-agent works at a time. Two sub-agents in one checkout change the same files, and the `just check` of one fails on the unfinished work of the other.
<!-- VARIANT main -->
- A sub-agent commits on `main`.
<!-- VARIANT branch -->
- A sub-agent commits on the branch of its issue, `<n>-<short-title>`, which starts at `main` and stays local. The orchestrator merges it after its review.
<!-- END VARIANT -->
- A sub-agent does not push, and it does not comment on the issue or close it. Pushes follow `CLAUDE.md`, section Commits.

## The issue

Name no person in the third person. Start a comment with its content, not with a label such as "Decided:".

- The title is the subject of the commit that closes the issue: `fix(<scope>): <what changes for the user>`.
- One issue is one change that one sub-agent can finish. Split a larger task, and say in each issue which issue comes before it.
- Read the code before you write the issue. Name the cause, the files and the functions. Give the numbers that you measured.
- The issue says what changes for a user. The way to build it goes into the brief.
- A new requirement goes into its issue as a comment, not into a file of the repository.
- An idea for later gets the label `proposal`.

The body has these parts, each only when it has content:

1. What happens today and why it is wrong, with the facts.
2. What the change does, as a list. A test or a look at the page can check each point.
3. `Check:` the test or the measurement that shows the result.
4. `Open:` the questions that only the user can answer.

```sh
@@ISSUE_CREATE_COMMAND@@
@@ISSUE_COMMENT_COMMAND@@
```

## The brief

A sub-agent knows only its brief and what it reads in the repository. `CLAUDE.md` and the topic files have the conventions and the rules, so a brief does not repeat them. It has what is specific to the issue.

Write the brief from the skeleton at the end of this page. Fill each `<…>`, and keep the other lines word for word: they lift the global rule against commits, set the limits and ask for the report. A small fix fills a few lines per part. After a context summary, read this page again before the next brief.

- **Find the facts first.** Read the code and the data, and give the files and functions under "What I found (verify it)".
- **Decide before you brief.** Make each decision that the issue leaves open: a sub-agent that finds an open decision guesses. List the decisions that are better made with the code in view, and ask for the reason in the report.
- **Ask for the cause before the fix.** When the cause is a guess, ask the sub-agent to reproduce the problem and to measure it first.
- **Give a method, not only a goal.** "No page is wider than the screen" needs a script that fails on overflow. "At any time" needs a run with a faked clock.
- **Set a limit on each thing that costs.** A real request, a paid call, a long run each get a count, a sum or a time. Say what the sub-agent must never print or store. Nothing runs with `.env.local`.
- **Give only the rules that the issue needs**, and the shared files that it may change. When the app runs in production, a migration keeps the existing data. The dev server of the user may run on port @@PORT@@: the sub-agent uses its own port and stops each process that it started.
- **Name the artifacts for your review**: the new wording, a sample of the output, a screenshot path, a measurement. For a visible change, the pages checked as `docs/ui.md` describes, and the pictures in `docs/screenshots/` that the change makes stale.
- **Name what a check cannot show.** Chromium does not show the layout bugs of Safari. Ask the sub-agent what it did not verify, and tell the user.
- **Leave `just ci` to the CI.** An issue that changes the build, the Nix files or the test layout asks for one run and says why.

## Before and after

1. Read the issue and all its comments. Read the code that it concerns. Make the open decisions. Ask the user only when the decision is theirs.
2. @@ASSIGN_COMMAND, if the forge shows who works on an issue@@ <!-- VARIANT branch -->Make the branch: `git switch -c <n>-<short-title> main`.<!-- END VARIANT --> Start the sub-agent with the brief.
3. After the report, read `git status`, the commits and the diff. Run `just check` again when the report leaves a doubt. Check that the topic files follow the change, and that their diff replaces text rather than appends it (`CLAUDE.md`, section Docs). Fix a small finding yourself.
4. Comment on the issue: what changed, the decisions, what is not verified, what the user must set or decide.
5. <!-- VARIANT branch -->Merge: `git switch main`, `git merge --no-ff -m "<issue title> (#<n>)" -m "Closes #<n>" <n>-<short-title>`, `git branch -d <n>-<short-title>`. Run `just check` when `main` had new commits.<!-- END VARIANT -->
6. Push as `CLAUDE.md`, section Commits, says. When a CI run fails, fix the cause before the next sub-agent starts.
7. Tell the user in a few lines what changed, what is not verified and what they must do.

## Long runs without the user

When the user released a queue of issues for a run without them:

- Work the issues in the order of the queue, one sub-agent at a time, each through all steps above.
- Stop at a decision that only the user can make: comment on the issue and take the next issue of the queue.

## Skeleton

```text
Implement issue #<n> of `@@REPO@@` in `@@PATH@@`: "<title>".
<Two or three sentences: what is wrong today, what is true after the change.>
Do the work yourself. Do not start sub-agents.

## 1. Start

- Read `CLAUDE.md` completely and follow it. You commit yourself, <on `main` | on the branch
  `<n>-<short-title>` | in the worktree `<path>`, which is never merged>, as its section Commits says.
  The user gave this permission for this repository. It overrides a global rule against commits.
  Do NOT change the branch, do NOT merge and do NOT push. Do NOT comment on the issue and do NOT close it.
- Read the issue with all comments: `@@ISSUE_VIEW_COMMAND@@`.
- Read the topic files <docs/<topic>.md>, and update them with the code.
- Read <sections of CLAUDE.md, files>.
- Load the skills <the code-quality skill of CLAUDE.md, section Tools; others>. Read <documentation> before you
  write the code.

What I found (verify it):

- `<file>` `<function>`: <what it does today>

## 2. Scope, with decisions

- **<point>.** <what to build, and the decision that the issue leaves open>

Decisions better made with the code in view (make them, give the reason in the report): <list>.

Not in scope: <next issue>, issues with the label `proposal`, a release, a deploy, `CHANGELOG.md`.

## 3. Rules

- <only the rules that this issue needs, with the limits>
- If a part of the scope turns out to be wrong or much larger than it looks, do the rest, and say so in
  the report instead of guessing.

## 4. When done

- `just check` passes and everything is committed, with `Refs #<n>` in each commit<, and `Closes #<n>` in
  the last (on `main` only)>. <browser check, screenshots, bench>
- Send one final report: the commits (hash and subject), the results of the checks, <artifacts>, the
  decisions with their reasons, what you did not verify, the open questions. Mark what you verified with a
  run and what you infer.
```
