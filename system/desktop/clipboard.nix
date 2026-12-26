{
  lib,
  pkgs,
  self,
  ...
}:
let
  localPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
  wl-paste = lib.getExe' pkgs.wl-clipboard "wl-paste";
  cliphist = lib.getExe localPkgs.cliphist-volatile;

  mkWatcher = type: {
    description = "cliphist ${type} clipboard listener";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";
    serviceConfig = {
      ExecStart = "${wl-paste} --type ${type} --watch ${cliphist} store";
      Restart = "on-failure";
      RestartSec = "1s";
    };
  };
in
{
  environment.systemPackages = [
    pkgs.wl-clipboard
    localPkgs.cliphist-volatile
  ];

  systemd.user.services = {
    cliphist-text = mkWatcher "text";
    cliphist-image = mkWatcher "image";
  };
}
