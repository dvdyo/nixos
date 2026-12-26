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
    direnv = {
      enable = true;
      enableFishIntegration = true;
      nix-direnv.enable = true;
    };

    zoxide = {
      enable = true;
      enableFishIntegration = true;
    };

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

    # Replaces 116 KB vendored Oh My Tmux with clean native NixOS tmux + Gruvbox theme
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
        set -ag terminal-overrides ",xterm-256color:RGB"
        set -g mouse on
        set -g renumber-windows on
        set -g focus-events on
        set -g prefix2 C-a
        bind C-a send-prefix -2
        bind - split-window -v -c "#{pane_current_path}"
        bind _ split-window -h -c "#{pane_current_path}"
        bind -T copy-mode-vi v send -X begin-selection
        bind -T copy-mode-vi y send -X copy-pipe-and-cancel "sh -c 'command -v wl-copy >/dev/null && wl-copy || cat >/dev/null'"

        set -g status-style "bg=${p.bg0},fg=${p.fg0}"
        set -g window-status-current-style "bg=${p.orange},fg=${p.bg0},bold"
        set -g pane-border-style "fg=${p.bg2}"
        set -g pane-active-border-style "fg=${p.blue}"
        set -g message-style "bg=${p.yellow},fg=${p.bg0},bold"
      '';
    };
  };

  # User-level CLI configs via Hjem (preserves ~/.config editability / hjem-impure)
  hjem.users.${user}.xdg.config.files = {
    "starship.toml".source = ./starship.toml;

    "tealdeer/config.toml".source = toml.generate "tealdeer-config.toml" {
      updates.auto_update = true;
    };

    "yazi/yazi.toml".source = toml.generate "yazi.toml" {
      mgr = {
        show_hidden = false;
        sort_by = "natural";
        sort_sensitive = false;
        sort_reverse = false;
        sort_dir_first = true;
      };
    };

    "yazi/keymap.toml".source = toml.generate "yazi-keymap.toml" {
      mgr.prepend_keymap = [
        {
          on = "<C-n>";
          run = "shell '${lib.getExe pkgs.ripdrag} -a -x \"$@\"' --confirm";
          desc = "Drag and drop via ripdrag";
        }
      ];
    };

    "yazi/theme.toml".source = ./yazi-theme.toml;
  };

  # Flat CLI toolset (replaces ~15 single-package mkEnableOption wrappers)
  environment.systemPackages = [
    pkgs.android-tools
    pkgs.chafa # Upstream nixpkgs chafa (1.18.3) already includes libwebp
    pkgs.eza
    pkgs.fd
    pkgs.fzf
    pkgs.microfetch
    pkgs.python3
    pkgs.ripdrag
    pkgs.ripgrep
    pkgs.starship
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
