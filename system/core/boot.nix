{ lib, ... }:
{
  boot.loader = {
    systemd-boot = {
      enable = lib.mkDefault true;
      editor = false;
    };
    efi.canTouchEfiVariables = lib.mkDefault true;
  };
}
