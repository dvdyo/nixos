{
  config,
  lib,
  pkgs,
  ...
}:
let
  sessionsDir = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
  tuigreet = lib.getExe pkgs.tuigreet;
  greeterCmd = "${tuigreet} --time --remember --remember-session --sessions ${sessionsDir}";
in
{
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = greeterCmd;
  };
}
