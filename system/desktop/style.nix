{
  config,
  lib,
  myLib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;
  inherit (config.users.users.${user}) home;
  p = myLib.palette;
  ini = pkgs.formats.ini { };

  gtkCommonSettings = {
    gtk-icon-theme-name = p.iconTheme;
    gtk-cursor-theme-name = p.cursorTheme;
    gtk-cursor-theme-size = p.cursorSize;
    gtk-font-name = "${p.font} 11";
    gtk-enable-event-sounds = 0;
    gtk-enable-input-feedback-sounds = 0;
    gtk-xft-antialias = 1;
    gtk-xft-hinting = 1;
    gtk-xft-hintstyle = "hintslight";
    gtk-xft-rgba = "rgb";
  };

  gtk3Settings = ini.generate "gtk3-settings.ini" {
    Settings = gtkCommonSettings // {
      gtk-theme-name = "gruvbox-dark";
      gtk-application-prefer-dark-theme = true;
    };
  };

  gtk4Settings = ini.generate "gtk4-settings.ini" {
    Settings = gtkCommonSettings;
  };

  gtkBookmarks = pkgs.writeText "gtk3-bookmarks" ''
    file://${home}/Documents Documents
    file://${home}/Downloads Downloads
    file://${home}/Pictures Pictures
    file://${home}/Videos Videos
  '';

  mkQtctConf = weight: ''
    [Appearance]
    style=kvantum
    icon_theme=${p.iconTheme}

    [Fonts]
    fixed="${p.font},11,-1,5,${toString weight},0,0,0,0,0"
    general="${p.font},11,-1,5,${toString weight},0,0,0,0,0"
  '';

  rgb =
    hex:
    let
      clean = myLib.stripHash hex;
      part = i: toString (lib.fromHexString (builtins.substring i 2 clean));
    in
    "${part 0},${part 2},${part 4}";

  muted = "#928374";

  mkKdeRole =
    {
      section,
      bg,
      bgAlt,
      fg,
      fgInactive ? muted,
    }:
    ''
      [${section}]
      BackgroundAlternate=${rgb bgAlt}
      BackgroundNormal=${rgb bg}
      DecorationFocus=${rgb p.orange}
      DecorationHover=${rgb p.blue}
      ForegroundActive=${rgb p.blue}
      ForegroundInactive=${rgb fgInactive}
      ForegroundLink=${rgb p.blue}
      ForegroundNegative=${rgb p.red}
      ForegroundNeutral=${rgb p.yellow}
      ForegroundNormal=${rgb fg}
      ForegroundPositive=${rgb p.green}
      ForegroundVisited=${rgb p.purple}
    '';

  kdeColorScheme = ''
    [ColorEffects:Disabled]
    Color=${rgb p.bg4}
    ColorAmount=0
    ColorEffect=0
    ContrastAmount=0.65
    ContrastEffect=1
    IntensityAmount=0.1
    IntensityEffect=2

    [ColorEffects:Inactive]
    ChangeSelectionColor=true
    Color=${rgb p.bg0}
    ColorAmount=0.025
    ColorEffect=2
    ContrastAmount=0.1
    ContrastEffect=2
    Enable=false
    IntensityAmount=0
    IntensityEffect=0

    ${mkKdeRole {
      section = "Colors:Button";
      bg = p.bg1;
      bgAlt = p.bg2;
      fg = p.fg0;
    }}
    ${mkKdeRole {
      section = "Colors:Complementary";
      bg = p.bgHard;
      bgAlt = p.bg0;
      fg = p.fg0;
    }}
    ${mkKdeRole {
      section = "Colors:Header";
      bg = p.bg0;
      bgAlt = p.bg1;
      fg = p.fg1;
    }}
    ${mkKdeRole {
      section = "Colors:Header][Inactive";
      bg = p.bg0;
      bgAlt = p.bg1;
      fg = p.fg0;
    }}
    ${mkKdeRole {
      section = "Colors:Selection";
      bg = p.bg4;
      bgAlt = p.bg5;
      fg = p.fgBright;
      fgInactive = p.fg0;
    }}
    ${mkKdeRole {
      section = "Colors:Tooltip";
      bg = p.bg1;
      bgAlt = p.bg2;
      fg = p.fg0;
    }}
    ${mkKdeRole {
      section = "Colors:View";
      bg = p.bgHard;
      bgAlt = p.bg0;
      fg = p.fg1;
    }}
    ${mkKdeRole {
      section = "Colors:Window";
      bg = p.bg0;
      bgAlt = p.bg1;
      fg = p.fg0;
    }}
    [General]
    ColorScheme=GruvboxMaterialDark
    Name=Gruvbox Material Dark
    shadeSortColumn=true

    [WM]
    activeBackground=${rgb p.bg0}
    activeBlend=${rgb p.fg1}
    activeForeground=${rgb p.fg1}
    inactiveBackground=${rgb p.bgHard}
    inactiveBlend=${rgb muted}
    inactiveForeground=${rgb muted}
  '';
in
{
  fonts = {
    packages = [
      pkgs.corefonts
      pkgs.noto-fonts
      pkgs.cascadia-code
      pkgs.noto-fonts-color-emoji
      pkgs.nerd-fonts.jetbrains-mono
    ];
    fontconfig = {
      useEmbeddedBitmaps = true;
      defaultFonts = {
        serif = [ "Noto Serif" ];
        sansSerif = [ "Noto Sans" ];
        monospace = [ p.fontShort ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
      };
    }
  ];

  qt = {
    enable = true;
    platformTheme = "qt5ct";
    style = "kvantum";
  };

  environment = {
    pathsToLink = [ "/share/Kvantum" ];

    systemPackages = [
      pkgs.gruvbox-dark-gtk
      pkgs.gruvbox-plus-icons
      pkgs.phinger-cursors
      (pkgs.gruvbox-kvantum.override { variant = "Gruvbox-Dark-Blue"; })
    ];

    sessionVariables = {
      GTK2_RC_FILES = "${home}/.gtkrc-2.0";
      XCURSOR_THEME = p.cursorTheme;
      XCURSOR_SIZE = toString p.cursorSize;
      QT_QPA_PLATFORM = "wayland;xcb";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      SAL_USE_VCLPLUGIN = "gtk3";
    };
  };

  systemd.user.tmpfiles.users.${user}.rules = [
    "d %h/.config/gtk-3.0 0755 - - -"
    "C %h/.config/gtk-3.0/bookmarks 0644 - - - ${gtkBookmarks}"
  ];

  hjem.users.${user} = {
    files.".gtkrc-2.0".text = ''
      gtk-theme-name="gruvbox-dark"
      gtk-icon-theme-name="${p.iconTheme}"
      gtk-font-name="${p.font} 11"
      gtk-cursor-theme-name="${p.cursorTheme}"
      gtk-cursor-theme-size=${toString p.cursorSize}
    '';

    xdg = {
      config.files = {
        "gtk-3.0/settings.ini".source = gtk3Settings;
        "gtk-4.0/settings.ini".source = gtk4Settings;

        "gtk-3.0/gtk.css".text = ''
          scrollbar {
            -GtkScrollbar-has-backward-stepper: 0;
            -GtkScrollbar-has-forward-stepper: 0;
          }
        '';

        # gruvbox-dark-gtk has no gtk-4.0 theme; style libadwaita via per-user CSS
        "gtk-4.0/gtk.css".text = ''
          @define-color accent_color ${p.orange};
          @define-color accent_bg_color ${p.orange};
          @define-color accent_fg_color ${p.bgHard};

          @define-color destructive_color ${p.redAlt};
          @define-color destructive_bg_color ${p.redAlt};
          @define-color destructive_fg_color ${p.bgHard};

          @define-color success_color ${p.green};
          @define-color success_bg_color ${p.green};
          @define-color success_fg_color ${p.bgHard};

          @define-color warning_color ${p.yellow};
          @define-color warning_bg_color ${p.yellow};
          @define-color warning_fg_color ${p.bgHard};

          @define-color error_color ${p.redAlt};
          @define-color error_bg_color ${p.redAlt};
          @define-color error_fg_color ${p.bgHard};

          @define-color window_bg_color ${p.bg0};
          @define-color window_fg_color ${p.fg1};
          @define-color view_bg_color ${p.bgHard};
          @define-color view_fg_color ${p.fg1};

          @define-color headerbar_bg_color ${p.bg0};
          @define-color headerbar_fg_color ${p.fg1};
          @define-color headerbar_border_color ${p.bg2};
          @define-color headerbar_backdrop_color ${p.bg0};
          @define-color headerbar_shade_color rgba(0, 0, 0, 0.36);

          @define-color sidebar_bg_color ${p.bgHard};
          @define-color sidebar_fg_color ${p.fg1};
          @define-color sidebar_backdrop_color ${p.bgHard};

          @define-color card_bg_color ${p.bg1};
          @define-color card_fg_color ${p.fg1};
          @define-color card_border_color ${p.bg2};

          @define-color dialog_bg_color ${p.bg0};
          @define-color dialog_fg_color ${p.fg1};

          @define-color popover_bg_color ${p.bg1};
          @define-color popover_fg_color ${p.fg1};

          @define-color shade_color rgba(0, 0, 0, 0.36);
          @define-color scrollbar_outline_color rgba(0, 0, 0, 0.5);
        '';

        "qt5ct/qt5ct.conf".text = mkQtctConf 50;
        "qt6ct/qt6ct.conf".text = mkQtctConf 400;
        "Kvantum/kvantum.kvconfig".text = ''
          [General]
          theme=Gruvbox-Dark-Blue
        '';
        # KDE/Kirigami apps (e.g. EasyEffects 8) read KColorScheme from kdeglobals.
        "kdeglobals".text = ''
          ${kdeColorScheme}
          [Icons]
          Theme=${p.iconTheme}

          [KDE]
          widgetStyle=kvantum
        '';
      };

      data.files."color-schemes/GruvboxMaterialDark.colors".text = kdeColorScheme;
    };
  };
}
