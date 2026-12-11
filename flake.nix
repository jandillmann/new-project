{
  description = "new-project: a Claude Code plugin that scaffolds new projects";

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
      # The templates hold `@@PLACEHOLDER@@` and do not parse before the skill fills them.
      templates = [ "^skills/new-project/templates/" ];
    in
    {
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
              nixfmt = {
                enable = true;
                excludes = templates;
              };
              just-format = {
                enable = true;
                name = "just --fmt";
                entry = "${pkgs.lib.getExe pkgs.just} --unstable --fmt";
                files = "^justfile$";
                pass_filenames = false;
              };
              check-json = {
                enable = true;
                excludes = templates;
              };
              check-toml = {
                enable = true;
                excludes = templates;
              };
              check-yaml = {
                enable = true;
                excludes = templates;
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

      devShells = forEachSupportedSystem (
        { pkgs, system }:
        {
          default = pkgs.mkShell {
            packages =
              with pkgs;
              [
                just
                git-cliff
                jq
                prek
                nixfmt
              ]
              ++ self.checks.${system}.git-hooks.enabledPackages;

            shellHook = self.checks.${system}.git-hooks.shellHook;
          };
        }
      );
    };
}
