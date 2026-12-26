{
  config,
  lib,
  pkgs,
  ...
}:
let
  toml = pkgs.formats.toml { };
in
{
  programs.vim.enable = true;

  environment.systemPackages = [ pkgs.helix ];
  environment.sessionVariables.EDITOR = lib.mkDefault "hx";

  hjem.users.${config.my.user.name}.xdg.config.files."helix/config.toml".source =
    toml.generate "helix-config.toml"
      {
        theme = "gruvbox-material";
        editor = {
          line-number = "relative";
          cursorline = true;
          color-modes = true;
          idle-timeout = 250;
          bufferline = "multiple";
          true-color = true;
          lsp.display-messages = true;
          statusline = {
            left = [
              "mode"
              "spinner"
            ];
            center = [
              "file-name"
              "read-only-indicator"
              "file-modification-indicator"
            ];
            right = [
              "diagnostics"
              "selections"
              "position"
              "file-encoding"
            ];
            separator = "│";
          };
        };
        keys.normal = {
          esc = [
            "collapse_selection"
            "keep_primary_selection"
          ];
        };
      };
}
