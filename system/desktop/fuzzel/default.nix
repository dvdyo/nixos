{
  config,
  lib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;

  rofimojiDesktopItem = pkgs.makeDesktopItem {
    name = "rofimoji";
    desktopName = "Rofimoji";
    comment = "Pick emojis, nerd fonts, and symbols";
    icon = "face-smile";
    exec = lib.getExe pkgs.rofimoji;
    terminal = false;
    categories = [ "Utility" ];
    noDisplay = false;
  };
in
{
  environment.systemPackages = [
    pkgs.fuzzel
    pkgs.rofimoji
    rofimojiDesktopItem
  ];

  hjem.users.${user}.xdg.config.files = {
    "fuzzel/fuzzel.ini".source = ./fuzzel.ini;
    "rofimoji.rc".text = ''
      prompt = " "
      files = [nerd_font, kaomoji, gothic]
      selector = fuzzel
      clipboarder = wl-copy
      action = copy
    '';
  };
}
