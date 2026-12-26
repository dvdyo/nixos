{
  config,
  myLib,
  ...
}:
let
  p = myLib.palette;
in
{
  programs.waybar.enable = true;
  # Inherit the graphical session PATH so helvum and notify-send resolve
  systemd.user.services.waybar.enableDefaultPath = false;

  hjem.users.${config.my.user.name}.xdg.config.files = {
    "waybar/config".source = ./config;
    "waybar/style.css".source = ./style.css;
    "waybar/colors.css".text = ''
      @define-color bg ${p.bg0};
      @define-color fg ${p.fg0};
      @define-color hover_bg ${p.bg4};
      @define-color orange ${p.orange};
      @define-color yellow ${p.yellow};
      @define-color green ${p.green};
      @define-color aqua ${p.aqua};
      @define-color red ${p.red};
      @define-color blue ${p.blue};
      @define-color purple ${p.purple};
    '';
  };
}
