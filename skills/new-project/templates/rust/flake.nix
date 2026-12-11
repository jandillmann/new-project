{
  description = "@@DESCRIPTION@@";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      rust-overlay,
      git-hooks,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forEachSupportedSystem =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import nixpkgs {
              inherit system;
              overlays = [
                rust-overlay.overlays.default
                self.overlays.default
              ];
            };
          }
        );
    in
    {
      overlays.default = final: prev: {
        rustToolchain = final.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
        rustPlatformPinned = final.makeRustPlatform {
          cargo = final.rustToolchain;
          rustc = final.rustToolchain;
        };
        @@NAME@@ = final.callPackage ./nix/package.nix { rustPlatform = final.rustPlatformPinned; };
        # nixpkgs links cargo-outdated against the system SQLite without providing it.
        cargo-outdated = prev.cargo-outdated.overrideAttrs (old: {
          buildInputs = old.buildInputs ++ [ final.sqlite ];
        });
      };

      packages = forEachSupportedSystem (
        { pkgs, ... }:
        {
          inherit (pkgs) @@NAME@@;
          default = pkgs.@@NAME@@;
        }
        # VARIANT docker: keep when the project card deploys a docker image.
        // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          docker = pkgs.callPackage ./nix/docker.nix {
            # The commit time instead of 1970, so the image stays reproducible.
            created =
              let
                date = self.lastModifiedDate;
                part = start: length: builtins.substring start length date;
              in
              "${part 0 4}-${part 4 2}-${part 6 2}T${part 8 2}:${part 10 2}:${part 12 2}Z";
          };
        }
        # END VARIANT
      );

      checks = forEachSupportedSystem (
        { pkgs, system }:
        {
          # Builds the release and runs the tests in the sandbox.
          package = pkgs.@@NAME@@;
          git-hooks = git-hooks.lib.${system}.run {
            src = ./.;
            package = pkgs.prek;
            hooks = {
              convco = {
                enable = true;
                # convco refuses the message of a merge commit.
                entry = pkgs.lib.getExe (
                  pkgs.writeShellApplication {
                    name = "convco-commit-msg";
                    runtimeInputs = with pkgs; [ convco ];
                    text = ''
                      read -r subject < "$1" || true
                      if [[ $subject == "Merge branch "* ]]; then
                        exit 0
                      fi
                      convco check --from-stdin < "$1"
                    '';
                  }
                );
              };
              rustfmt = {
                enable = true;
                packageOverrides = {
                  cargo = pkgs.rustToolchain;
                  rustfmt = pkgs.rustToolchain;
                };
              };
              nixfmt.enable = true;
              just-format = {
                enable = true;
                name = "just --fmt";
                entry = "${pkgs.lib.getExe pkgs.just} --unstable --fmt";
                files = "^justfile$";
                pass_filenames = false;
              };
              check-toml.enable = true;
              check-yaml.enable = true;
              doc-size = {
                enable = true;
                name = "doc size";
                # LLMs append text; the limits of CLAUDE.md, section Docs, stop the growth.
                entry = pkgs.lib.getExe (
                  pkgs.writeShellApplication {
                    name = "doc-size";
                    text = ''
                      status=0
                      for f in "$@"; do
                        case "$f" in
                          CLAUDE.md) max=16000 ;;
                          docs/*.md) max=24000 ;;
                          *) continue ;;
                        esac
                        size=$(wc -c < "$f")
                        if [ "$size" -gt "$max" ]; then
                          echo "$f has $size bytes, the limit is $max. Cut it as CLAUDE.md, section Docs, says."
                          status=1
                        fi
                      done
                      exit "$status"
                    '';
                  }
                );
                files = "^(CLAUDE\\.md|docs/.*\\.md)$";
              };
              check-added-large-files.enable = true;
              check-merge-conflicts.enable = true;
              end-of-file-fixer.enable = true;
              trim-trailing-whitespace = {
                enable = true;
                # Upstream includes `pre-push` in default stages.
                stages = [ "pre-commit" ];
              };
            };
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);

      devShells = forEachSupportedSystem (
        { pkgs, system }:
        {
          default = pkgs.mkShell {
            packages =
              with pkgs;
              [
                rustToolchain
                rust-analyzer
                cargo-edit
                cargo-outdated
                cargo-deny
                just
                git-cliff
                prek
                nixfmt
                @@FORGE_CLI@@
              ]
              ++ self.checks.${system}.git-hooks.enabledPackages;

            env = {
              # Required by rust-analyzer
              RUST_SRC_PATH = "${pkgs.rustToolchain}/lib/rustlib/src/rust/library";
            };

            # Install the git hooks on shell entry: realise the generated config as a
            # gitignored /nix/store symlink, then (re)install the prek hooks per stage.
            # Messages go to stderr, so the output of `nix develop --command` stays clean.
            shellHook =
              let
                gitHooks = self.checks.${system}.git-hooks.config;
              in
              ''
                GIT_WC=$(git rev-parse --show-toplevel)

                if ! readlink "''${GIT_WC}/.pre-commit-config.yaml" >/dev/null \
                  || [[ $(readlink "''${GIT_WC}/${gitHooks.configPath}") != ${gitHooks.configFile} ]]; then

                  [ -L "''${GIT_WC}/${gitHooks.configPath}" ] && unlink "''${GIT_WC}/${gitHooks.configPath}"

                  if [ -e "''${GIT_WC}/${gitHooks.configPath}" ]; then
                    echo 1>&2 "WARNING: Refusing to install hooks because of an existing config at ${gitHooks.configPath}"
                  else
                    nix-store --add-root "''${GIT_WC}/${gitHooks.configPath}" --indirect --realise ${gitHooks.configFile} >/dev/null
                    ${pkgs.lib.getExe gitHooks.package} uninstall -c ${gitHooks.configPath} --all --quiet

                    for stage in ${pkgs.lib.concatStringsSep " " gitHooks.installStages}; do
                      if [[ "$stage" == "manual" ]]; then
                        continue
                      fi
                      ${pkgs.lib.getExe gitHooks.package} install -c ${gitHooks.configPath} -t $stage >&2
                    done
                  fi
                fi
              '';
          };
        }
      );
    };
}
