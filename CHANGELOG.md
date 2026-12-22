# Changelog

All notable changes to new-project are in this file, the newest first.
`just release` writes the section of a version from the commit messages since the version before it.

## [0.4.1] - 2026-12-22

### Added

- Propose opus with effort xhigh for the orchestrator (`4fd0ccc`)
- Read the llms.txt of topcoat at the pinned version (`dce111e`)

## [0.4.0] - 2026-12-21

### Added

- Keep every name in the code english, whatever the language of the ui (`23af594`)
- Ask for tenants and keep their data apart from the start (`3d1287d`)
- Take the look of an existing app of the user (`3eea39d`)
- Give a sub-agent a lower effort for a simple issue (`65708b2`)
- Keep the recipes in docs/recipes.md (`869b66a`)
- Add the demo data and the screenshots as early issues (`9ff78ec`)

### Fixed

- Let the user open the dev server and sign in from another device (`2fef2e4`)
- Keep the dev server of the user running during the checks (`efb621f`)

## [0.3.0] - 2026-12-14

### Added

- List all commits of a version without a change for the user (`5dc65df`)

### Fixed

- Pass the arguments of a just recipe on to its command (`b4d1f2b`)
- Leave the heading of the version out of a gitea release (`e70eaf8`)

## [0.2.0] - 2026-12-13

### Added

- Add the access, write and response rules of a web app (`bd2bd65`)

### Fixed

- Release the first version of a typescript project (`1229383`)

## [0.1.1] - 2026-12-11

### Performance

- Create the github release from CHANGELOG.md without nix (`9391ca6`)

## [0.1.0] - 2026-12-11

### Added

- Add the common files and the docs of a new project (`06f4a84`)
- Add the rust flake, justfile and nix package (`d9117e9`)
- Add the typescript flake and justfile, with a nix package and a nixos module (`4026224`)
- Add the pipelines for github, gitlab and gitea (`b12ad9b`)
- Add the new-project skill (`fb3eb70`)
