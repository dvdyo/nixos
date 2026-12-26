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
  toml = pkgs.formats.toml { };
in
{
  programs = {
    direnv.enable = true;
    zoxide.enable = true;
    starship.enable = true;

    bat = {
      enable = true;
      settings = {
        theme = "gruvbox-dark";
        italic-text = "always";
      };
    };

    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };
      flake = config.my.user.flakePath;
    };

    tmux = {
      enable = true;
      baseIndex = 1;
      clock24 = true;
      customPaneNavigationAndResize = true;
      escapeTime = 10;
      historyLimit = 5000;
      keyMode = "vi";
      terminal = "tmux-256color";
      extraConfig = ''
        set -as terminal-features ",xterm-256color:RGB"
        set -g allow-passthrough on
        set -s set-clipboard on
        set -g mouse on
        set -g renumber-windows on
        set -g focus-events on
        set -g prefix2 C-a
        bind C-a send-prefix -2
        bind - split-window -v -c "#{pane_current_path}"
        bind _ split-window -h -c "#{pane_current_path}"
        bind -T copy-mode-vi v send -X begin-selection
        bind -T copy-mode-vi y send -X copy-pipe-and-cancel "${lib.getExe' pkgs.wl-clipboard "wl-copy"}"

        set -g status-style "bg=${p.bg0},fg=${p.fg0}"
        set -g window-status-current-style "bg=${p.orange},fg=${p.bg0},bold"
        set -g pane-border-style "fg=${p.bg2}"
        set -g pane-active-border-style "fg=${p.blue}"
        set -g message-style "bg=${p.yellow},fg=${p.bg0},bold"
      '';
    };
  };

  hjem.users.${user}.xdg.config.files = {
    "starship.toml".source = ./starship.toml;

    "tealdeer/config.toml".source = toml.generate "tealdeer-config.toml" {
      updates.auto_update = true;
    };

    "yazi/keymap.toml".source = toml.generate "yazi-keymap.toml" {
      mgr.prepend_keymap = [
        {
          on = "<C-n>";
          run = "shell '${lib.getExe pkgs.ripdrag} -a -x \"$@\"' --orphan";
          desc = "Drag and drop via ripdrag";
        }
      ];
    };

    "yazi/theme.toml".source = ./yazi-theme.toml;
  };

  environment.systemPackages = [
    pkgs.android-tools
    pkgs.chafa
    pkgs.eza
    pkgs.fd
    pkgs.fzf
    pkgs.microfetch
    pkgs.python3
    pkgs.ripdrag
    pkgs.ripgrep
    pkgs.tealdeer
    pkgs.tree
    pkgs.yazi
    # Archive utilities
    pkgs._7zip-zstd
    pkgs.libarchive
    pkgs.unrar
    pkgs.unzip
    pkgs.zip
  ];
}
