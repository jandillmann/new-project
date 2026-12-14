# Changelog

All notable changes to new-project are in this file, the newest first.
`just release` writes the section of a version from the commit messages since the version before it.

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
