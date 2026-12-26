{
  config,
  pkgs,
  ...
}:
let
  ini = pkgs.formats.ini { };
in
{
  environment.systemPackages = [ pkgs.keepassxc ];

  hjem.users.${config.my.user.name}.xdg.config.files."keepassxc/keepassxc.ini".source =
    ini.generate "keepassxc.ini"
      {
        General = {
          ConfigVersion = 2;
        };
        GUI = {
          MinimizeToTray = false;
          MinimizeOnClose = false;
          ShowTrayIcon = false;
        };
        Browser = {
          Enabled = true;
        };
      };
}
