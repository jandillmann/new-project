# Show the available recipes
default:
    @just --list

# Validate the plugin and run the git hooks
check:
    #!/usr/bin/env bash
    set -euo pipefail
    if command -v claude >/dev/null; then
        claude plugin validate .
    else
        echo "claude not found: skipped the plugin validation"
    fi
    prek run --all-files

# Format the flake
fmt:
    nixfmt flake.nix

# The git hooks in the Nix sandbox
ci:
    nix flake check

# Preview the changelog entries for the unreleased commits
changelog:
    git-cliff --unreleased

# Set the plugin version, write the changelog, commit and tag; push yourself: release 0.2.0
release version:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! [[ "{{ version }}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then echo "version must be X.Y.Z"; exit 1; fi
    if [ "$(git branch --show-current)" != main ]; then echo "not on main"; exit 1; fi
    if [ -n "$(git status --porcelain)" ]; then echo "working tree is dirty"; exit 1; fi
    if git rev-parse -q --verify "refs/tags/{{ version }}" >/dev/null; then echo "tag {{ version }} exists"; exit 1; fi
    # Installed copies update only when this version changes.
    jq --arg v "{{ version }}" '.version = $v' .claude-plugin/plugin.json > plugin.json.tmp
    mv plugin.json.tmp .claude-plugin/plugin.json
    git-cliff --tag "{{ version }}" --output CHANGELOG.md
    # git-cliff ends with blank lines; the end-of-file hook wants exactly one newline.
    printf '%s\n' "$(cat CHANGELOG.md)" > CHANGELOG.md.tmp && mv CHANGELOG.md.tmp CHANGELOG.md
    git add .claude-plugin/plugin.json CHANGELOG.md
    git commit -m "chore(release): {{ version }}"
    git tag -a "{{ version }}" -m "{{ version }}"
    echo "Push with: git push --atomic origin main {{ version }}"
