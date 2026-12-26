{ lib, ... }:
{
  services.sunshine = {
    enable = true;
    autoStart = false;
    # Keep CAP_SYS_ADMIN disabled (PipeWire capture works without it);
    # set to true only if DRM/KMS capture is required.
    capSysAdmin = false;
    # Restrict Sunshine ports to tailscale0 below instead of all interfaces.
    openFirewall = false;
  };

  networking.firewall.interfaces.tailscale0 = {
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

  # Override upstream sunshine module's `mkDefault true` (priority 1000) while
  # yielding to a host's plain `services.avahi.enable = true` (priority 100).
  services.avahi.enable = lib.mkOverride 900 false;
}
