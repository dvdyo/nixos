{
  fuzzel,
  lib,
  libnotify,
  libvirt,
  makeDesktopItem,
  symlinkJoin,
  virt-manager,
  writeShellApplication,
}:
let
  bin = writeShellApplication {
    name = "vm-menu";
    runtimeInputs = [
      fuzzel
      libnotify
      libvirt
      virt-manager
    ];
    text = builtins.readFile ./vm-menu.sh;
  };

  desktopItem = makeDesktopItem {
    name = "vm-menu";
    desktopName = "VM Menu";
    comment = "Start, connect, shutdown, or reboot a libvirt VM";
    icon = "virt-manager";
    exec = lib.getExe bin;
    categories = [
      "System"
      "Utility"
    ];
  };
in
symlinkJoin {
  name = "vm-menu";
  paths = [
    bin
    desktopItem
  ];
  meta = {
    mainProgram = "vm-menu";
    platforms = lib.platforms.linux;
  };
}
