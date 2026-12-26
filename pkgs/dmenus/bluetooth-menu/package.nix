{
  bluez,
  coreutils,
  fuzzel,
  gawk,
  gnugrep,
  gnused,
  lib,
  libnotify,
  makeDesktopItem,
  symlinkJoin,
  writeShellApplication,
  scanTimeout ? 8,
}:
let
  bin = writeShellApplication {
    name = "bluetooth-menu";
    runtimeInputs = [
      bluez
      coreutils
      fuzzel
      gawk
      gnugrep
      gnused
      libnotify
    ];
    text = "SCAN_TIMEOUT=${toString scanTimeout}\n" + builtins.readFile ./bluetooth-menu.sh;
  };

  desktopItem = makeDesktopItem {
    name = "bluetooth-menu";
    desktopName = "Bluetooth Menu";
    comment = "Fuzzel wrapper for bluetoothctl";
    icon = "bluetooth";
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
  name = "bluetooth-menu";
  paths = [
    bin
    desktopItem
  ];
  meta.mainProgram = "bluetooth-menu";
}
