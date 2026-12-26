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
in
{
  environment.systemPackages = [
    pkgs.wl-clipboard
    localPkgs.cliphist-volatile
  ];

  systemd.user.services = {
    cliphist-text = {
      description = "cliphist text clipboard listener";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${wl-paste} --type text --watch ${cliphist} store";
        Restart = "on-failure";
        RestartSec = "1s";
      };
    };

    cliphist-image = {
      description = "cliphist image clipboard listener";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${wl-paste} --type image --watch ${cliphist} store";
        Restart = "on-failure";
        RestartSec = "1s";
      };
    };
  };
}
