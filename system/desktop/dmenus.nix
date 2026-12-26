{
  config,
  pkgs,
  self,
  ...
}:
let
  user = config.my.user.name;
  ini = pkgs.formats.ini { };
  localPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  environment.systemPackages = [
    localPkgs.audio-menu
    localPkgs.bluetooth-menu
    localPkgs.keepass-menu
    localPkgs.nh-search
    localPkgs.power-menu
    localPkgs.tailscale-menu
    localPkgs.vm-menu
    pkgs.networkmanager_dmenu
    pkgs.helvum
    pkgs.pavucontrol
  ];

  # Upstream parses cmd_base = "fuzzel" via shlex.split, auto-appending --dmenu and --password.
  hjem.users.${user}.xdg.config.files."networkmanager-dmenu/config.ini".source =
    ini.generate "networkmanager-dmenu-config.ini"
      {
        dmenu = {
          dmenu_command = "fuzzel --cache /dev/null";
          wifi_icons = "󰤯󰤟󰤢󰤥󰤨";
          format = "{name:<{max_len_name}s}  {sec:<{max_len_sec}s} {icon:>4}";
        };
        dmenu_passphrase = {
          obscure = true;
        };
        editor = {
          gui_if_available = false;
          terminal = "footclient";
        };
      };
}
