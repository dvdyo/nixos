{ config, ... }:
{
  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
  };

  # With iwd backend, MAC randomization must be configured in iwd directly.
  # "network" produces a stable per-SSID randomized MAC.
  networking.wireless.iwd.settings.General = {
    AddressRandomization = "network";
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      # Never ever turning this shit on again
      DNSOverTLS = "false";
      DNSSEC = "false";
      FallbackDNS = [
        "1.1.1.1#cloudflare-dns.com"
        "9.9.9.9#dns.quad9.net"
        "8.8.8.8#dns.google"
      ];
    };
  };

  users.users.${config.my.user.name}.extraGroups = [ "networkmanager" ];

  systemd.services.NetworkManager-wait-online.enable = false;

  services.tailscale.enable = true;
}
