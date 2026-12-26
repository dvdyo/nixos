{
  lib,
  pkgs,
  ...
}:
{
  programs.fish = {
    enable = true;

    shellAliases = {
      l = null;
      ll = null;
    };

    shellAbbrs = {
      lg = "lazygit";
      gd = "git diff";
      ga = "git add .";
      gc = "git commit -am";
      gl = "git log";
      gs = "git status";
      gst = "git stash";
      gsp = "git stash pop";
      gp = "git push";
      gpl = "git pull";
      gsw = "git switch";
      gsm = "git switch main";
      gb = "git branch";
      gbd = "git branch -d";
      gco = "git checkout";
      gsh = "git show";
      l = "ls";
      ll = "ls -l";
      la = "ls -a";
      lla = "ls -la";
      ez = "eza --icons --group-directories-first -1";
    };

    shellFunctions.fish_user_key_bindings.body = ''
      ${lib.getExe pkgs.fzf} --fish | source
    '';

    interactiveShellInit = ''
      set -g fish_greeting
      set -g fish_key_bindings fish_vi_key_bindings

      set -g fish_color_autosuggestion brblack
      set -g fish_color_command normal
      set -g fish_color_comment red
      set -g fish_color_error brred
      set -g fish_color_param cyan
      set -g fish_color_redirection cyan --bold
      set -g fish_color_search_match white --background=brblack
      set -g fish_color_selection white --bold --background=brblack

      if not set -q NOFETCH; and not set -q TMUX; and test "$SHLVL" -eq 1
        ${lib.getExe pkgs.microfetch}
      end
    '';
  };
}
