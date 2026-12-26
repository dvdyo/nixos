{
  lib,
  pkgs,
  ...
}:
{
  programs.fish = {
    enable = true;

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

    interactiveShellInit = ''
      set -g fish_greeting

      # Enable vi bindings first, then layer fzf bindings on top so Ctrl+R / Ctrl+T / Alt+C
      # work in both vi insert and default modes without being clobbered.
      fish_vi_key_bindings
      ${lib.getExe pkgs.fzf} --fish | source

      # Foot OSC 7 (CWD tracking) & OSC 133 (prompt jumping / command zones).
      # Configured here rather than programs.foot.enableFishIntegration because foot.nix
      # sets term = "xterm-256color" for SSH compatibility, which trips upstream's foot* guard.
      if test "$TERM" != "dumb"
        function update_cwd_osc --on-variable PWD --description 'Notify terminals when $PWD changes'
          if status --is-command-substitution || set -q INSIDE_EMACS
            return
          end
          printf \e\]7\;file://%s%s\e\\ $hostname (string escape --style=url $PWD)
        end

        update_cwd_osc

        function mark_prompt_start --on-event fish_prompt
          echo -en "\e]133;A\e\\"
        end

        function foot_cmd_start --on-event fish_preexec
          echo -en "\e]133;C\e\\"
        end

        function foot_cmd_end --on-event fish_postexec
          echo -en "\e]133;D\e\\"
        end

        ${lib.getExe pkgs.starship} init fish | source
      end

      # Colors
      set -g fish_color_autosuggestion brblack
      set -g fish_color_cancel -r
      set -g fish_color_command normal
      set -g fish_color_comment red
      set -g fish_color_cwd green
      set -g fish_color_cwd_root red
      set -g fish_color_end green
      set -g fish_color_error brred
      set -g fish_color_escape brcyan
      set -g fish_color_history_current --bold
      set -g fish_color_host normal
      set -g fish_color_host_remote yellow
      set -g fish_color_normal normal
      set -g fish_color_operator brcyan
      set -g fish_color_param cyan
      set -g fish_color_quote yellow
      set -g fish_color_redirection cyan --bold
      set -g fish_color_search_match white --background=brblack
      set -g fish_color_selection white --bold --background=brblack
      set -g fish_color_status red
      set -g fish_color_user brgreen
      set -g fish_color_valid_path --underline

      if not set -q NOFETCH
        ${lib.getExe pkgs.microfetch}
      end
    '';
  };
}
