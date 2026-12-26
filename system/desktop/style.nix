{
  config,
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

    xdg.config.files = {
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
    };
  };
}
