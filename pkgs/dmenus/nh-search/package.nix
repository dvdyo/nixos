{
  foot,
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
  mkSearchApp =
    {
      name,
      scriptFile,
      desktopName,
      comment,
      extraRuntimeInputs ? [ ],
    }:
    let
      bin = writeShellApplication {
        inherit name;
        runtimeInputs = [
          fuzzel
          jq
          libnotify
          nh
          wl-clipboard
          xdg-utils
        ]
        ++ extraRuntimeInputs;
        text = lib.concatMapStrings (f: builtins.readFile f + "\n") [
          ./lib.sh
          scriptFile
        ];
      };
      desktopItem = makeDesktopItem {
        inherit
          name
          desktopName
          comment
          ;
        icon = "nix-snowflake";
        exec = lib.getExe bin;
        categories = [
          "System"
          "Utility"
        ];
      };
    in
    [
      bin
      desktopItem
    ];
in
symlinkJoin {
  name = "nh-search";
  paths = lib.concatMap mkSearchApp [
    {
      name = "nh-search-packages";
      scriptFile = ./search-packages.sh;
      desktopName = "Nix Search Packages";
      comment = "Fuzzel wrapper for nh search packages";
      extraRuntimeInputs = [ foot ];
    }
    {
      name = "nh-search-options";
      scriptFile = ./search-options.sh;
      desktopName = "Nix Search Options";
      comment = "Fuzzel wrapper for nh search options";
    }
  ];
  meta.platforms = lib.platforms.linux;
}
