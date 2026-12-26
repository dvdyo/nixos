{ lib }:
{
  # Centralized Gruvbox Material Dark (Medium) palette shared across desktop modules.
  palette = {
    bgHard = "#1d2021";
    bg0 = "#282828";
    bg1 = "#32302f";
    bg2 = "#3c3836";
    bg3 = "#45403d";
    bg4 = "#504945";
    bg5 = "#5a524c";
    grey0 = "#7c6f64";
    grey1 = "#928374";
    grey2 = "#a89984";
    fg0 = "#d4be98";
    fg1 = "#ddc7a1";
    fgBright = "#e2cca9";
    red = "#ea6962";
    redAlt = "#ea698c";
    orange = "#e78a4e";
    yellow = "#d8a657";
    green = "#a9b665";
    aqua = "#89b482";
    blue = "#7daea3";
    purple = "#d3869b";
    font = "JetBrainsMono Nerd Font";
    fontShort = "JetBrainsMono NF";
    cursorTheme = "phinger-cursors-dark";
    cursorSize = 24;
    iconTheme = "Gruvbox-Plus-Dark";
  };

  # Strip leading '#' for apps like Foot / Fuzzel that expect bare hex values.
  stripHash = lib.removePrefix "#";
}
