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

  # Configure networkmanager_dmenu for fuzzel: pass `--cache /dev/null` via
  # dmenu_command and set dmenu_passphrase.obscure = true so upstream appends
  # `--password` on passphrase prompts (cmd_base is "fuzzel" after shlex.split).
  hjem.users.${user}.xdg.config.files."networkmanager-dmenu/config.ini".source =
    ini.generate "networkmanager-dmenu-config.ini"
      {
        dmenu = {
          dmenu_command = "fuzzel --cache /dev/null";
          highlight = true;
          wifi_icons = "󰤯󰤟󰤢󰤥󰤨";
          format = "{name:<{max_len_name}s}  {sec:<{max_len_sec}s} {icon:>4}";
        };
        dmenu_passphrase = {
          obscure = true;
        };
        editor = {
          terminal = "footclient";
        };
      };
}
