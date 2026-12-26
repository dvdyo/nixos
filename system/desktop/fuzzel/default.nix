{
  config,
  lib,
  myLib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;
  p = myLib.palette;
  hex = myLib.stripHash;
  ini = pkgs.formats.ini { };

  rofimojiDesktopItem = pkgs.makeDesktopItem {
    name = "rofimoji";
    desktopName = "Rofimoji";
    comment = "Pick emojis, nerd fonts, and symbols";
    icon = "face-smile";
    exec = lib.getExe pkgs.rofimoji;
    categories = [ "Utility" ];
  };
in
{
  environment.systemPackages = [
    pkgs.fuzzel
    pkgs.rofimoji
    rofimojiDesktopItem
  ];

  hjem.users.${user}.xdg.config.files = {
    "fuzzel/fuzzel.ini".source = ini.generate "fuzzel.ini" {
      main = {
        terminal = "footclient -a '{cmd}' -T '{cmd}' {cmd}";
        font = "${p.fontShort}:size=12.5";
        icon-theme = p.iconTheme;
        lines = 12;
        width = 70;
        horizontal-pad = 24;
        vertical-pad = 12;
        inner-pad = 8;
      };
      colors = {
        background = "${hex p.bg0}f2";
        text = "${hex p.fg0}ff";
        match = "${hex p.orange}ff";
        selection = "${hex p.bg4}ff";
        selection-text = "${hex p.fg0}ff";
        selection-match = "${hex p.red}ff";
        prompt = "${hex p.aqua}ff";
        placeholder = "${hex p.bg5}ff";
        input = "${hex p.fg0}ff";
        counter = "${hex p.bg5}ff";
        message = "${hex p.fg0}ff";
      };
      border = {
        width = 0;
        radius = 6;
      };
    };

    "rofimoji.rc".text = ''
      prompt = " "
      files = [emojis, nerd_font, kaomoji, gothic]
      selector = fuzzel
      clipboarder = wl-copy
      action = copy
    '';
  };
}
