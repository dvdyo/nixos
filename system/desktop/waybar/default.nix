{ config, ... }:
{
  programs.waybar.enable = true;

  hjem.users.${config.my.user.name}.xdg.config.files = {
    "waybar/config".source = ./config;
    "waybar/style.css".source = ./style.css;
    "waybar/colors.css".source = ./colors.css;
  };
}
