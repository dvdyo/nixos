{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.my) user;
  gitIni = pkgs.formats.gitIni { };
in
{
  programs.git.enable = true;

  environment.systemPackages = [ pkgs.lazygit ];

  hjem.users.${user.name}.xdg.config.files."git/config".source = gitIni.generate "gitconfig" {
    user = {
      inherit (user) name;
    }
    // lib.optionalAttrs (user.email != null) {
      inherit (user) email;
    };
    init.defaultBranch = "main";
    pull.rebase = true;
  };
}
