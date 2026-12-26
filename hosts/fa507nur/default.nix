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

  # Personal identity, disk layout & host-specific overrides (all isolated here for clean forking)
  my = {
    user = {
      name = "dvd";
      description = "DVD";
      email = "153532812+dvdyo@users.noreply.github.com";
      flakePath = "/home/dvd/nixos-v2";
    };

    # Encrypted Btrfs disk layout matching this laptop's NVMe drive
    disko = {
      enable = true;
      device = "/dev/disk/by-id/nvme-Samsung_SSD_990_PRO_1TB_S7HDNJ0Y323676X";
      espSize = "2G";
      swapSize = "40G"; # Matches existing swapfile on disk; can shrink on next format
      allowDiscards = true;
    };

    # Host-specific desktop, media & sysmon overrides
    niri.extraConfigFiles = [ ./monitors.kdl ];
    mpv.displayFpsOverride = 144;
    btop.package = pkgs.btop-cuda;

    # Approximate non-residential coordinates for gammastep day/night curve
    gammastep = {
      lat = 48.34;
      lon = 39.19;
    };
  };

  users.users.${user} = {
    # Initial password for first bootstrap only (change with passwd on first login)
    initialPassword = "password";
    # Personal SSH key (never authorized by default for cloners)
    openssh.authorizedKeys.keyFiles = [ ./authorized_keys ];
  };

  # Samsung / Xerox SPL laser printer driver
  services.printing.drivers = [ pkgs.splix ];

  # Laptop internal microphone EasyEffects autoload (ASUS FA507NUR PCI audio bus)
  hjem.users.${user}.xdg.data.files."easyeffects/autoload/input/alsa_input.pci-0000_05_00.6.analog-stereo:Internal Microphone.json".source =
    ../../system/apps/media/easyeffects/internal-mic.json;
}
