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
  symlinkJoin,
  wl-clipboard,
  writeShellApplication,
  wtype,
  database ? null,
  maxAttempts ? 3,
}:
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
      wl-clipboard
      wtype
    ];
    text =
      (
        if database != null then
          "DB=${lib.escapeShellArg database}\n"
        else
          ''DB="''${KEEPASS_DB:-$HOME/.local/share/PasswordDB/Passwords.kdbx}"'' + "\n"
      )
      + "MAX_ATTEMPTS=${toString maxAttempts}\n"
      + builtins.readFile ./keepass-menu.sh;
  };

  desktopItem = makeDesktopItem {
    name = "keepass-menu";
    desktopName = "KeePass Menu";
    comment = "Fuzzel wrapper for keepassxc-cli";
    icon = "keepassxc";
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
  name = "keepass-menu";
  paths = [
    bin
    desktopItem
  ];
  meta.mainProgram = "keepass-menu";
}
