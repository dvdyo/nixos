{
  coreutils,
  fuzzel,
  gnugrep,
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
      coreutils
      fuzzel
      gnugrep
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
    terminal = false;
    categories = [
      "System"
      "Utility"
    ];
    noDisplay = false;
  };
in
symlinkJoin {
  name = "vm-menu";
  paths = [
    bin
    desktopItem
  ];
  meta.mainProgram = "vm-menu";
}
