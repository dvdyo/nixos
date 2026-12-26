{
  coreutils,
  fuzzel,
  jq,
  lib,
  libnotify,
  makeDesktopItem,
  symlinkJoin,
  tailscale,
  wl-clipboard,
  writeShellApplication,
}:
let
  bin = writeShellApplication {
    name = "tailscale-menu";
    # Do NOT include pkgs.polkit here: its pkexec binary is not setuid on NixOS
    # and would shadow the setuid wrapper at /run/wrappers/bin/pkexec.
    runtimeInputs = [
      coreutils
      fuzzel
      jq
      libnotify
      tailscale
      wl-clipboard
    ];
    text = builtins.readFile ./tailscale-menu.sh;
  };

  desktopItem = makeDesktopItem {
    name = "tailscale-menu";
    desktopName = "Tailscale Menu";
    comment = "Manage Tailscale connection, exit nodes, and peers";
    icon = "preferences-system-network-sharing";
    exec = lib.getExe bin;
    categories = [
      "System"
      "Network"
    ];
    keywords = [
      "vpn"
      "tailnet"
      "exit-node"
      "network"
    ];
  };
in
symlinkJoin {
  name = "tailscale-menu";
  paths = [
    bin
    desktopItem
  ];
  meta = {
    mainProgram = "tailscale-menu";
    platforms = lib.platforms.linux;
  };
}
