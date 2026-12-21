# UI

The rules of the UI of a project are in `templates/docs/ui.md`.

## Questions for the interview

- An existing app of the user whose look this one takes: its repository or a running instance. Then the design proposal takes its tokens, fonts, components and layout patterns, instead of two or three looks of its own.
- The look: a calm tool UI, a dense dashboard, a mobile-first app, pixel art or a game. Ask for an app or a site the user likes.
- Components: shadcn (styled components as source in the repo, the theme in CSS variables) for a usable look fast, or a headless library with styles of the project for a look of its own. `reference/languages.md` has the details for TypeScript.
- Themes: light and dark, following the system, with a switch.
- Languages of the UI: one, or several with one translation file per feature and language.
- Installed app (PWA with a service worker and push) or a plain site.
- The widths that matter: phone (390 px), tablet (820 px), desktop (1440 px).

## Design proposal

The first issue of a project with a UI. The user picks the look from pictures, not from a description.

1. The sub-agent builds the shell of the app (layout, navigation, one sample page with realistic data) in two or three variants of the look from the interview, or in the look of the existing app. It builds them in a git worktree in the work data directory, which is never merged. The brief names the worktree as the place of its commits, and the sub-agent runs `nix develop` there, so the hooks run in the worktree.
2. It takes screenshots of each variant at 390 px and 1440 px, light and dark, and reports their paths.
3. The orchestrator shows the variants side by side. The user picks one, or parts of several.
4. The orchestrator writes the choice into the section Look of `docs/ui.md`, commits it with `Closes #<n>`, and removes the worktree.

The next issue builds the shell in the chosen look.

## Screenshots

Use the browser tool of the harness when it works. Else run Playwright with the browsers of nixpkgs (`nixpkgs#playwright-driver.browsers`), or headless Chromium from nixpkgs. Run one browser at a time, and put the scripts into the work data directory.
