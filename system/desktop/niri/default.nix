{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.niri;
  user = config.my.user.name;

  baseConfigFiles = [
    ./input.kdl
    ./layout.kdl
    ./binds.kdl
    ./animations.kdl
    ./overview.kdl
    ./cursor.kdl
    ./windowrules.kdl
  ];
in
{
  options.my.niri.extraConfigFiles = lib.mkOption {
    type = lib.types.listOf lib.types.path;
    default = [ ];
    description = "Additional host-specific KDL config files appended to Niri's config (e.g. monitors.kdl).";
  };

  config = {
    programs.niri = {
      enable = true;
      useNautilus = false;
    };

    # Niri 26.04 spawns xwayland-satellite natively on demand when present on PATH.
    environment.systemPackages = [
      pkgs.brightnessctl
      pkgs.xwayland-satellite
    ];

    hjem.users.${user}.xdg.config.files."niri/config.kdl".text = lib.concatStringsSep "\n" (
      map builtins.readFile (baseConfigFiles ++ cfg.extraConfigFiles)
    );
  };
}
