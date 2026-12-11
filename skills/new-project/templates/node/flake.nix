{
  description = "@@DESCRIPTION@@";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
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
            pkgs = nixpkgs.legacyPackages.${system};
          }
        );
    in
    {
      # VARIANT nix-package: the project card ships a Nix package or a NixOS module.
      packages = forEachSupportedSystem (
        { pkgs, ... }:
        pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          default = pkgs.callPackage ./nix/package.nix { };
        }
      );
      # VARIANT nixos-module: needs the variant nix-package too.
      nixosModules.default = import ./nix/module.nix self;
      # END VARIANT

      checks = forEachSupportedSystem (
        { pkgs, system }:
        {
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
              nixfmt.enable = true;
              prettier-pnpm = {
                enable = true;
                name = "prettier";
                # The Prettier of package.json with its plugins. The sandbox of `nix flake check` has no node_modules.
                entry = pkgs.lib.getExe (
                  pkgs.writeShellApplication {
                    name = "prettier-pnpm";
                    runtimeInputs = with pkgs; [
                      nodejs_26
                      pnpm_12
                    ];
                    text = ''
                      if [ -d node_modules ]; then
                        exec pnpm exec prettier --write --ignore-unknown "$@"
                      fi
                    '';
                  }
                );
              };
              just-format = {
                enable = true;
                name = "just --fmt";
                entry = "${pkgs.lib.getExe pkgs.just} --unstable --fmt";
                files = "^justfile$";
                pass_filenames = false;
              };
              check-yaml.enable = true;
              check-toml.enable = true;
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
        # VARIANT nix-package
        // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          package = self.packages.${system}.default;
        }
        # VARIANT nixos-module
        // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          # Boots the module in a VM; needs KVM on the builder.
          vm = import ./nix/vm-test.nix {
            inherit pkgs;
            module = self.nixosModules.default;
          };
        }
        # END VARIANT
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);

      devShells = forEachSupportedSystem (
        { pkgs, system }:
        {
          default = pkgs.mkShell {
            # VARIANT playwright: the browsers of nixpkgs, with WebKit; @playwright/test in package.json has the version of playwright-driver.
            env = {
              PLAYWRIGHT_BROWSERS_PATH = pkgs.playwright-driver.browsers;
              PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
            };
            # END VARIANT

            packages =
              with pkgs;
              [
                git-cliff
                @@FORGE_CLI@@
                just
                nodejs_26
                pnpm_12
                prek
              ]
              ++ self.checks.${system}.git-hooks.enabledPackages;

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
