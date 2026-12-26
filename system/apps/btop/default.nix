{
  config,
  lib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;
in
{
  options.my.btop.package = lib.mkPackageOption pkgs "btop" { };

  config = {
    environment.systemPackages = [ config.my.btop.package ];

    hjem.users.${user}.xdg.config.files = {
      "btop/btop.conf".source = ./btop.conf;
      "btop/themes/gruvbox_material_dark.theme".source = ./gruvbox_material_dark.theme;
    };
  };
}
