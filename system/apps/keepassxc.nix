{
  config,
  pkgs,
  ...
}:
let
  user = config.my.user.name;
  ini = pkgs.formats.ini { };
  keepassxcIni = ini.generate "keepassxc.ini" {
    General.ConfigVersion = 2;
  };
in
{
  environment.systemPackages = [ pkgs.keepassxc ];

  # Seed keepassxc.ini only when absent so KeePassXC can persist runtime state.
  systemd.user.tmpfiles.users.${user}.rules = [
    "d %h/.config/keepassxc 0700 - - -"
    "C %h/.config/keepassxc/keepassxc.ini 0600 - - - ${keepassxcIni}"
  ];
}
