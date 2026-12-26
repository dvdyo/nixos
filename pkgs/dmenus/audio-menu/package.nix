{
  fuzzel,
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
      fuzzel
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
  };
in
symlinkJoin {
  name = "audio-menu";
  paths = [
    bin
    desktopItem
  ];
  meta = {
    mainProgram = "audio-menu";
    platforms = lib.platforms.linux;
  };
}
