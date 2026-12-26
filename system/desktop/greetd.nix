{
  config,
  lib,
  pkgs,
  ...
}:
let
  sessionsDir = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
in
{
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session = {
      command = "${lib.getExe pkgs.tuigreet} --time --remember --remember-session --sessions ${sessionsDir}";
      user = "greeter";
    };
  };
}
