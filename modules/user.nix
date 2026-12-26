{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.user;
  inherit (lib) mkOption types;
in
{
  imports = [
    inputs.hjem.nixosModules.default
  ];

  options.my.user = {
    name = mkOption {
      type = types.str;
      description = "Primary user account name.";
    };

    description = mkOption {
      type = types.str;
      default = cfg.name;
      description = "Full display name (GECOS) for the primary user.";
    };

    email = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Git email for the primary user.";
    };

    flakePath = mkOption {
      type = types.str;
      default = "${config.users.users.${cfg.name}.home}/nixos";
      description = "Local path to this NixOS flake (used by nh).";
    };
  };

  config = {
    users.users.${cfg.name} = {
      isNormalUser = true;
      inherit (cfg) description;
      extraGroups = [ "wheel" ];
      shell = lib.mkIf config.programs.fish.enable pkgs.fish;
    };

    hjem = {
      # Required for hjem-impure revert semantics (overwrites managed dotfiles on rebuild).
      clobberByDefault = true;
      extraModules = [
        inputs.hjem-impure.hjemModules.default
      ];
      users.${cfg.name}.impure.enable = true;
    };
  };
}
