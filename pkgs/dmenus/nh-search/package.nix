{
  coreutils,
  fuzzel,
  jq,
  lib,
  libnotify,
  makeDesktopItem,
  nh,
  symlinkJoin,
  wl-clipboard,
  writeShellApplication,
  xdg-utils,
}:
let
  mkSearchScript =
    name: scriptFile:
    writeShellApplication {
      inherit name;
      runtimeInputs = [
        coreutils
        fuzzel
        jq
        libnotify
        nh
        wl-clipboard
        xdg-utils
      ];
      text = lib.concatMapStrings (f: builtins.readFile f + "\n") [
        ./lib.sh
        scriptFile
      ];
    };

  searchPackages = mkSearchScript "nh-search-packages" ./search-packages.sh;
  searchOptions = mkSearchScript "nh-search-options" ./search-options.sh;

  packagesDesktop = makeDesktopItem {
    name = "nh-search-packages";
    desktopName = "Nix Search Packages";
    comment = "Fuzzel wrapper for nh search packages";
    icon = "nix-snowflake";
    exec = lib.getExe searchPackages;
    terminal = false;
    categories = [
      "System"
      "Utility"
    ];
    noDisplay = false;
  };

  optionsDesktop = makeDesktopItem {
    name = "nh-search-options";
    desktopName = "Nix Search Options";
    comment = "Fuzzel wrapper for nh search options";
    icon = "nix-snowflake";
    exec = lib.getExe searchOptions;
    terminal = false;
    categories = [
      "System"
      "Utility"
    ];
    noDisplay = false;
  };
in
symlinkJoin {
  name = "nh-search";
  paths = [
    searchPackages
    searchOptions
    packagesDesktop
    optionsDesktop
  ];
  meta.mainProgram = "nh-search-packages";
}
