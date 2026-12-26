{
  coreutils,
  fuzzel,
  gawk,
  gnugrep,
  jq,
  keepassxc,
  lib,
  libnotify,
  makeDesktopItem,
  niri,
  symlinkJoin,
  wl-clipboard,
  writeShellApplication,
  wtype,
  database ? null,
  maxAttempts ? 3,
}:
assert builtins.isInt maxAttempts && maxAttempts >= 1;
let
  bin = writeShellApplication {
    name = "keepass-menu";
    runtimeInputs = [
      coreutils
      fuzzel
      gawk
      gnugrep
      jq
      keepassxc
      libnotify
      niri
      wl-clipboard
      wtype
    ];
    runtimeEnv = {
      MAX_ATTEMPTS = toString maxAttempts;
    }
    // lib.optionalAttrs (database != null) {
      DEFAULT_DB = database;
    };
    text = builtins.readFile ./keepass-menu.sh;
  };

  desktopItem = makeDesktopItem {
    name = "keepass-menu";
    desktopName = "KeePass Menu";
    comment = "Fuzzel wrapper for keepassxc-cli";
    icon = "keepassxc";
    exec = lib.getExe bin;
    categories = [
      "System"
      "Utility"
    ];
  };
in
symlinkJoin {
  name = "keepass-menu";
  paths = [
    bin
    desktopItem
  ];
  meta = {
    mainProgram = "keepass-menu";
    platforms = lib.platforms.linux;
  };
}
