{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Tailscale-only LocalSend by default; hosts can override openFirewall = true for LAN multicast.
  programs.localsend = {
    enable = true;
    openFirewall = lib.mkDefault false;
  };

  networking.firewall.interfaces.${config.services.tailscale.interfaceName} = {
    allowedTCPPorts = [ 53317 ];
    allowedUDPPorts = [ 53317 ];
  };

  environment.systemPackages = [
    pkgs.antigravity-cli
    pkgs.ayugram-desktop
    pkgs.codex
    pkgs.freerdp
    pkgs.libreoffice
    pkgs.nicotine-plus
    pkgs.obsidian
    pkgs.qbittorrent
    pkgs.ungoogled-chromium
    pkgs.vesktop
  ];
}
