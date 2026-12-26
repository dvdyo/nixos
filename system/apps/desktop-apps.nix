{
  lib,
  pkgs,
  ...
}:
{
  # Tailscale-only LocalSend by default; hosts can override openFirewall = true for LAN multicast
  programs.localsend = {
    enable = true;
    openFirewall = lib.mkDefault false;
  };

  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [ 53317 ];
    allowedUDPPorts = [ 53317 ];
  };

  # Flat list of desktop apps that require no NixOS module boilerplate
  environment.systemPackages = [
    # Secondary browser
    pkgs.ungoogled-chromium
    # Office & Notes
    pkgs.libreoffice
    pkgs.obsidian
    # Socials
    pkgs.ayugram-desktop
    pkgs.vesktop
    # P2P
    pkgs.nicotine-plus
    pkgs.qbittorrent
    # Remote Desktop
    pkgs.freerdp
    # AI Coding Agents ("evilBackdoors")
    pkgs.antigravity-cli
    pkgs.codex
  ];
}
