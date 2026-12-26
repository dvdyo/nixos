{ config, ... }:
{
  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";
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
      DNSOverTLS = "opportunistic";
      DNSSEC = "allow-downgrade";
      Domains = [ "~." ];
      DNS = [ "1.1.1.1#cloudflare-dns.com" ];
      FallbackDNS = [
        "9.9.9.9#dns.quad9.net"
        "8.8.8.8#dns.google"
      ];
    };
  };

  users.users.${config.my.user.name}.extraGroups = [ "networkmanager" ];

  # Speed up boot times
  systemd.services.NetworkManager-wait-online.enable = false;

  services.tailscale.enable = true;
}
