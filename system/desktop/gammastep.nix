{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.gammastep;
  user = config.my.user.name;
  ini = pkgs.formats.ini { };
in
{
  options.my.gammastep = {
    lat = lib.mkOption {
      type = lib.types.float;
      default = 50.0;
      description = "Approximate latitude for gammastep solar curve.";
    };
    lon = lib.mkOption {
      type = lib.types.float;
      default = 30.0;
      description = "Approximate longitude for gammastep solar curve.";
    };
  };

  config = {
    environment.systemPackages = [ pkgs.gammastep ];

    hjem.users.${user}.xdg.config.files."gammastep/config.ini".source = ini.generate "gammastep.ini" {
      general = {
        location-provider = "manual";
        temp-day = 6000;
        temp-night = 3200;
      };
      manual = {
        inherit (cfg) lat lon;
      };
    };

    systemd.user.services.gammastep = {
      description = "Gammastep screen color temperature adjuster";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

      serviceConfig = {
        ExecStart = lib.getExe pkgs.gammastep;
        Restart = "on-failure";
        RestartSec = "3s";
      };
    };
  };
}
