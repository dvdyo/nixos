{
  config,
  lib,
  myLib,
  pkgs,
  ...
}:
let
  p = myLib.palette;
in
{
  environment.systemPackages = [
    pkgs.mako
    pkgs.libnotify
  ];

  systemd.user.services.mako = {
    description = "Mako Notification Daemon";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = lib.getExe pkgs.mako;
      Restart = "always";
      RestartSec = "1s";
    };
  };

  hjem.users.${config.my.user.name}.xdg.config.files."mako/config".text = ''
    # Mako Configuration (Gruvbox Material Dark)
    layer=overlay
    max-history=50
    sort=-time

    anchor=top-right
    width=350
    height=150
    margin=20
    padding=15
    border-size=1
    border-radius=2

    font=${p.font} 10
    background-color=${p.bg0}f0
    text-color=${p.fg0}
    border-color=${p.bg0}
    progress-color=over ${p.blue}

    icons=1
    max-icon-size=48
    icon-path=${pkgs.gruvbox-plus-icons}/share/icons/${p.iconTheme}

    default-timeout=5000
    ignore-timeout=0

    [urgency=critical]
    border-color=${p.red}
    default-timeout=0
  '';
}
