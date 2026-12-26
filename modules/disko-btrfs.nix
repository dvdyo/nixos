{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.my.disko;
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    types
    ;
in
{
  imports = [
    inputs.disko.nixosModules.disko
  ];

  options.my.disko = {
    enable = mkEnableOption "encrypted Btrfs + LUKS Disko layout";

    device = mkOption {
      type = types.str;
      description = "Target block device path (e.g. /dev/disk/by-id/...).";
    };

    espSize = mkOption {
      type = types.str;
      default = "2G";
      description = "EFI System Partition size.";
    };

    swapSize = mkOption {
      type = types.str;
      default = "16G";
      description = "Btrfs swapfile size.";
    };

    allowDiscards = mkOption {
      type = types.bool;
      default = true;
      description = "Enable TRIM/discard passthrough on the LUKS container.";
    };
  };

  config = mkIf cfg.enable {
    disko.devices.disk.main = {
      type = "disk";
      inherit (cfg) device;
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            label = "boot";
            size = cfg.espSize;
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=077" ];
            };
          };
          luks = {
            size = "100%";
            label = "luks";
            content = {
              type = "luks";
              name = "crypted";
              settings = {
                bypassWorkqueues = true;
                inherit (cfg) allowDiscards;
              };
              content = {
                type = "btrfs";
                extraArgs = [
                  "-L"
                  "nixos"
                  "-f"
                ];
                subvolumes = {
                  "/root" = {
                    mountpoint = "/";
                    mountOptions = [
                      "subvol=root"
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/persist" = {
                    mountpoint = "/persist";
                    mountOptions = [
                      "subvol=persist"
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/log" = {
                    mountpoint = "/var/log";
                    mountOptions = [
                      "subvol=log"
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/home" = {
                    mountpoint = "/home";
                    mountOptions = [
                      "subvol=home"
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/nix" = {
                    mountpoint = "/nix";
                    mountOptions = [
                      "subvol=nix"
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  # Note: Btrfs ignores per-subvolume nodatacow when the fs is
                  # already mounted with compress=zstd; CoW is disabled via
                  # systemd.tmpfiles.rules (+C) below instead.
                  "/libvirt" = {
                    mountpoint = "/var/lib/libvirt/images";
                    mountOptions = [
                      "subvol=libvirt"
                      "noatime"
                    ];
                  };
                  "/swap" = {
                    mountpoint = "/swap";
                    swap.swapfile.size = cfg.swapSize;
                  };
                };
              };
            };
          };
        };
      };
    };

    fileSystems."/persist".neededForBoot = true;
    fileSystems."/var/log".neededForBoot = true;

    # Properly disable CoW on VM disk images directory (chattr +C).
    systemd.tmpfiles.rules = [
      "h /var/lib/libvirt/images - - - - +C"
    ];
  };
}
