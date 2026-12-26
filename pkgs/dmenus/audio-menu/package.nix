{
  coreutils,
  fuzzel,
  gawk,
  jq,
  lib,
  libnotify,
  makeDesktopItem,
  pipewire,
  symlinkJoin,
  wireplumber,
  writeShellApplication,
}:
let
  bin = writeShellApplication {
    name = "audio-menu";
    runtimeInputs = [
      coreutils
      fuzzel
      gawk
      jq
      libnotify
      pipewire
      wireplumber
    ];
    text = builtins.readFile ./audio-menu.sh;
  };

  desktopItem = makeDesktopItem {
    name = "audio-menu";
    desktopName = "Audio Menu";
    comment = "Switch default PipeWire audio output or input device";
    icon = "multimedia-volume-control";
    exec = lib.getExe bin;
    terminal = false;
    categories = [
      "AudioVideo"
      "Audio"
      "Utility"
    ];
    keywords = [
      "sound"
      "volume"
      "output"
      "input"
      "sink"
      "source"
      "microphone"
      "headphones"
      "speakers"
    ];
    noDisplay = false;
  };
in
symlinkJoin {
  name = "audio-menu";
  paths = [
    bin
    desktopItem
  ];
  meta.mainProgram = "audio-menu";
}
