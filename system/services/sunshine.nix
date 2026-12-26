{
  config,
  lib,
  ...
}:
{
  services.sunshine = {
    enable = true;
    autoStart = false;
    capSysAdmin = false;
    openFirewall = false;
  };

  networking.firewall.interfaces.${config.services.tailscale.interfaceName} = {
    allowedTCPPorts = [
      47984
      47989
      47990
      48010
    ];
    allowedUDPPorts = [
      47998
      47999
      48000
      48002
      48010
    ];
  };

  # Beat upstream sunshine's mkDefault (1000) while yielding to host-level true (100).
  services.avahi.enable = lib.mkOverride 900 false;
}
