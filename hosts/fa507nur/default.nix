{
  config,
  pkgs,
  ...
}:
let
  user = config.my.user.name;
in
{
  imports = [
    ./hardware.nix
    ../../system/core
    ../../system/shell
    ../../system/desktop
    ../../system/services
    ../../system/services/openssh.nix
    ../../system/services/sunshine.nix
    ../../system/apps
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "fa507nur";
  system.stateVersion = "26.05";

  my = {
    user = {
      name = "dvd";
      description = "DVD";
      email = "153532812+dvdyo@users.noreply.github.com";
      flakePath = "/home/dvd/nixos-v2";
    };

    disko = {
      enable = true;
      device = "/dev/disk/by-id/nvme-Samsung_SSD_990_PRO_1TB_S7HDNJ0Y323676X";
      espSize = "2G";
      swapSize = "40G"; # Matches existing swapfile on disk; can shrink on next format
      allowDiscards = true;
    };

    niri.extraConfigFiles = [
      ./monitors.kdl
      ./windowrules.kdl
    ];
    mpv.displayFpsOverride = 144;
    btop.package = pkgs.btop-cuda;

    # Approximate coordinates
    gammastep = {
      lat = 48.34;
      lon = 39.19;
    };
  };

  users.users.${user} = {
    initialPassword = "password";
    openssh.authorizedKeys.keyFiles = [ ./authorized_keys ];
  };

  # Samsung / Xerox SPL driver
  services.printing.drivers = [ pkgs.splix ];

  # Host-specific EasyEffects presets & device autoloads (internal mic + UGREEN USB headphones)
  hjem.users.${user}.xdg.data.files = {
    "easyeffects/autoload/input/alsa_input.pci-0000_05_00.6.analog-stereo:Internal Microphone.json".source =
      ./internal-mic.json;
    "easyeffects/output/headphones-eq.json".source = ./headphones-eq.json;
    "easyeffects/autoload/output/alsa_output.usb-Realtek_UGREEN_CM720_USB_Audio_202312130006-00.analog-stereo:Headphones.json".source =
      ./headphones-autoload.json;
  };
}
