{
  lib,
  myLib,
  pkgs,
  ...
}:
let
  p = myLib.palette;
  hex = myLib.stripHash;
in
{
  programs.foot = {
    enable = true;
    # Fish 4+ emits OSC 7/133 natively, and term = "xterm-256color" trips upstream's foot* guard.
    enableFishIntegration = false;

    settings = {
      main = {
        font = "${p.font}:size=11";
        term = "xterm-256color";
        pad = "12x12";
        letter-spacing = 0.5;
      };
      csd.preferred = "none";
      mouse.hide-when-typing = "yes";
      colors-dark = {
        alpha = 0.95;
        background = hex p.bg0;
        foreground = hex p.fg0;

        regular0 = hex p.bg1;
        regular1 = hex p.red;
        regular2 = hex p.green;
        regular3 = hex p.yellow;
        regular4 = hex p.blue;
        regular5 = hex p.purple;
        regular6 = hex p.aqua;
        regular7 = hex p.fg0;

        bright0 = hex p.bg5;
        bright1 = hex p.red;
        bright2 = hex p.green;
        bright3 = hex p.yellow;
        bright4 = hex p.blue;
        bright5 = hex p.purple;
        bright6 = hex p.aqua;
        bright7 = hex p.fgBright;

        selection-foreground = hex p.fg0;
        selection-background = hex p.bg4;
        urls = hex p.yellow;
      };
    };
  };

  systemd.user.services.foot-server = {
    description = "Foot Terminal Server";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    # Inherit the graphical session PATH instead of NixOS's minimal default PATH
    enableDefaultPath = false;
    restartIfChanged = false;
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      ExecStart = "${lib.getExe pkgs.foot} --server";
      Restart = "on-failure";
      RestartSec = "1s";
    };
  };
}
