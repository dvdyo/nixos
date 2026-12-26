{ lib, ... }:
{
  boot.loader = {
    systemd-boot = {
      enable = lib.mkDefault true;
      configurationLimit = lib.mkDefault 20;
      editor = lib.mkDefault false;
    };
    efi.canTouchEfiVariables = lib.mkDefault true;
  };
}
