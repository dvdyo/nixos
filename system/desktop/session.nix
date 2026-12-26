{ pkgs, ... }:
{
  programs.gtklock.enable = true;

  # Do not add pkgs.polkit_gnome to environment.systemPackages — it ships an
  # /etc/xdg/autostart entry that spawns a duplicate failing @autostart unit.
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "GNOME Polkit Authentication Agent";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";
    serviceConfig = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };

  xdg.mime.defaultApplications = {
    "application/pdf" = "org.pwmt.zathura.desktop";
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "video/*" = "mpv.desktop";
    "audio/*" = "mpv.desktop";
    "image/gif" = "mpv.desktop";
  };
}
