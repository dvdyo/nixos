{
  lib,
  pkgs,
  ...
}:
let
  awww = lib.getExe pkgs.awww;
  awww-daemon = lib.getExe' pkgs.awww "awww-daemon";
  grep = lib.getExe pkgs.gnugrep;
  sleep = lib.getExe' pkgs.coreutils "sleep";

  # Wait up to 10s (50 * 0.2s) for Wayland outputs; only run `awww restore` if
  # `awww query` succeeds so a timeout or missing cache never triggers a 1s restart loop.
  restoreWallpaper = pkgs.writeShellScript "awww-restore" ''
    i=0
    while [ "$i" -lt 50 ]; do
      if ${awww} query 2>/dev/null | ${grep} -q ":"; then
        ${awww} restore || true
        exit 0
      fi
      ${sleep} 0.2
      i=$((i + 1))
    done
    exit 0
  '';
in
{
  environment.systemPackages = [ pkgs.awww ];

  systemd.user.services.awww-daemon = {
    description = "Awww Wallpaper Daemon";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      ExecStart = awww-daemon;
      ExecStartPost = "${restoreWallpaper}";
      Restart = "on-failure";
      RestartSec = "1s";
    };
  };
}
