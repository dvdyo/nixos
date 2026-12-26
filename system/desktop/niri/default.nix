{
  config,
  lib,
  myLib,
  pkgs,
  ...
}:
let
  cfg = config.my.niri;
  user = config.my.user.name;
  p = myLib.palette;

  baseConfigFiles = [
    ./input.kdl
    ./layout.kdl
    ./binds.kdl
    ./animations.kdl
    ./overview.kdl
    ./windowrules.kdl
  ];

  cursorConfig = ''
    cursor {
        xcursor-theme "${p.cursorTheme}"
        xcursor-size ${toString p.cursorSize}

        hide-when-typing
        hide-after-inactive-ms 1000
    }
  '';

  configText = lib.concatStringsSep "\n" (
    map builtins.readFile baseConfigFiles
    ++ [ cursorConfig ]
    ++ map builtins.readFile cfg.extraConfigFiles
  );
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

    # Niri spawns xwayland-satellite on demand when present on PATH.
    environment.systemPackages = [
      pkgs.brightnessctl
      pkgs.xwayland-satellite
    ];

    hjem.users.${user}.xdg.config.files."niri/config.kdl".text = configText;
  };
}
