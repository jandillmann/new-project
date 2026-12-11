# The NixOS module `services.@@NAME@@`; the flake passes itself for the default package.
self:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.@@NAME@@;
  inherit (lib) mkOption types;
in
{
  options.services.@@NAME@@ = {
    enable = lib.mkEnableOption "@@NAME@@, @@ONE LINE@@";

    package = mkOption {
      type = types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "@@NAME@@.packages.\${system}.default";
      description = "The @@NAME@@ package.";
    };

    host = mkOption {
      type = types.str;
      default = "127.0.0.1";
      description = "The address of the web server (`HOST`).";
    };

    port = mkOption {
      type = types.port;
      default = 3000;
      description = "The port of the web server (`PORT`).";
    };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "A file with `KEY=value` lines for the secrets.";
    };

    settings = mkOption {
      type = types.attrsOf (
        types.oneOf [
          types.str
          types.int
          types.bool
        ]
      );
      default = { };
      description = "More environment variables of the service.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.@@NAME@@ = {
      description = "@@NAME@@";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      environment =
        lib.mapAttrs (_: value: if lib.isBool value then lib.boolToString value else toString value) cfg.settings
        // {
          HOST = cfg.host;
          PORT = toString cfg.port;
          @@DATA_DIR_VARIABLE@@ = "/var/lib/@@NAME@@";
        };
      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        EnvironmentFile = lib.mkIf (cfg.environmentFile != null) cfg.environmentFile;
        DynamicUser = true;
        StateDirectory = "@@NAME@@";
        StateDirectoryMode = "0700";
        UMask = "0077";
        Restart = "on-failure";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
      };
    };
  };
}
