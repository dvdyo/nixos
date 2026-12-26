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

  gtkSettings = ini.generate "gtk-settings.ini" {
    Settings = {
      gtk-theme-name = "gruvbox-dark";
      gtk-icon-theme-name = p.iconTheme;
      gtk-cursor-theme-name = p.cursorTheme;
      gtk-cursor-theme-size = p.cursorSize;
      gtk-font-name = "${p.font} 11";
      gtk-application-prefer-dark-theme = true;
      gtk-enable-event-sounds = 0;
      gtk-enable-input-feedback-sounds = 0;
      gtk-xft-antialias = 1;
      gtk-xft-hinting = 1;
      gtk-xft-hintstyle = "hintslight";
      gtk-xft-rgba = "rgb";
    };
  };

  qtctConf = ''
    [Appearance]
    style=kvantum
    icon_theme=${p.iconTheme}

    [Fonts]
    fixed="${p.font},11,-1,5,50,0,0,0,0,0"
    general="${p.font},11,-1,5,50,0,0,0,0,0"
  '';
in
{
  # --- Fonts ---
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

  # --- Qt Theming (Gruvbox Kvantum) ---
  qt = {
    enable = true;
    platformTheme = "qt5ct";
    style = "kvantum";
  };

  environment = {
    systemPackages = [
      pkgs.gruvbox-dark-gtk
      pkgs.gruvbox-plus-icons
      pkgs.phinger-cursors
      (pkgs.gruvbox-kvantum.override { variant = "Gruvbox-Dark-Blue"; })
    ];

    # --- Wayland, Cursor, GTK & Qt Session Environment ---
    sessionVariables = {
      GTK2_RC_FILES = "${home}/.gtkrc-2.0";
      XCURSOR_THEME = p.cursorTheme;
      XCURSOR_SIZE = toString p.cursorSize;
      QT_QPA_PLATFORM = "wayland;xcb";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      QSG_RENDER_LOOP = "threaded";
      SAL_USE_VCLPLUGIN = "gtk3";
    };
  };

  # --- GTK2, GTK3, GTK4/libadwaita & Qt User Dotfiles via Hjem ---
  hjem.users.${user} = {
    files.".gtkrc-2.0".text = ''
      gtk-theme-name="gruvbox-dark"
      gtk-icon-theme-name="${p.iconTheme}"
      gtk-font-name="${p.font} 11"
      gtk-cursor-theme-name="${p.cursorTheme}"
      gtk-cursor-theme-size=${toString p.cursorSize}
    '';

    xdg.config.files = {
      "gtk-3.0/settings.ini".source = gtkSettings;
      "gtk-4.0/settings.ini".source = gtkSettings;

      "gtk-3.0/gtk.css".text = ''
        scrollbar {
          -GtkScrollbar-has-backward-stepper: 0;
          -GtkScrollbar-has-forward-stepper: 0;
        }
      '';

      "gtk-3.0/bookmarks".text = ''
        file://${home}/Documents Documents
        file://${home}/Downloads Downloads
        file://${home}/Pictures Pictures
        file://${home}/Videos Videos
      '';

      # gruvbox-dark-gtk has no gtk-4.0 theme; style libadwaita via per-user CSS
      "gtk-4.0/gtk.css".text = ''
        /* Gruvbox Material Dark — GTK4 / libadwaita overrides */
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

      "qt5ct/qt5ct.conf".text = qtctConf;
      "qt6ct/qt6ct.conf".text = qtctConf;
      "Kvantum/kvantum.kvconfig".text = ''
        [General]
        theme=Gruvbox-Dark-Blue
      '';
    };
  };
}
