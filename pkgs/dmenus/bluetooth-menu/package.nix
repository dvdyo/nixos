{
  bluez,
  fuzzel,
  lib,
  libnotify,
  makeDesktopItem,
  symlinkJoin,
  writeShellApplication,
  scanTimeout ? 8,
}:
assert builtins.isInt scanTimeout && scanTimeout > 0;
let
  bin = writeShellApplication {
    name = "bluetooth-menu";
    runtimeInputs = [
      bluez
      fuzzel
      libnotify
    ];
    runtimeEnv = {
      SCAN_TIMEOUT = toString scanTimeout;
    };
    text = builtins.readFile ./bluetooth-menu.sh;
  };

  desktopItem = makeDesktopItem {
    name = "bluetooth-menu";
    desktopName = "Bluetooth Menu";
    comment = "Fuzzel wrapper for bluetoothctl";
    icon = "bluetooth";
    exec = lib.getExe bin;
    categories = [
      "System"
      "Utility"
    ];
  };
in
symlinkJoin {
  name = "bluetooth-menu";
  paths = [
    bin
    desktopItem
  ];
  meta = {
    mainProgram = "bluetooth-menu";
    platforms = lib.platforms.linux;
  };
}
