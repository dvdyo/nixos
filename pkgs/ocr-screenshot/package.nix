{
  grim,
  lib,
  libnotify,
  slurp,
  tesseract,
  wl-clipboard,
  writeShellApplication,
  languages ? [
    "eng"
    "ukr"
  ],
}:
let
  tesseractPkg = tesseract.override {
    enableLanguages = languages;
  };
in
writeShellApplication {
  name = "ocr-screenshot";
  runtimeInputs = [
    grim
    libnotify
    slurp
    tesseractPkg
    wl-clipboard
  ];
  text = ''
    region="$(slurp)" || exit 0
    [ -n "$region" ] || exit 0
    if [[ "$region" =~ [[:space:]]0x|x0$ ]]; then
      exit 0
    fi

    if ! content="$(
      grim -g "$region" - | tesseract - stdout \
        -l ${lib.escapeShellArg (lib.concatStringsSep "+" languages)} \
        --oem 1 \
        --psm 6 \
        -c load_system_dawg=1 \
        -c load_freq_dawg=1 \
        -c tessedit_char_blacklist="¦"
    )"; then
      notify-send -u critical -h int:transient:1 -- "OCR failed" "Screenshot or Tesseract failed" || true
      exit 1
    fi

    content="''${content//$'\f'/}"
    [[ -n "''${content//[[:space:]]/}" ]] || exit 0

    printf "%s" "$content" | wl-copy

    preview="''${content:0:200}"
    preview=''${preview//&/'&amp;'}
    preview=''${preview//</'&lt;'}
    preview=''${preview//>/'&gt;'}

    notify-send \
      -h int:transient:1 \
      -- \
      "OCR copied" \
      "<tt>$preview</tt>" || true
  '';
  meta = {
    mainProgram = "ocr-screenshot";
    platforms = lib.platforms.linux;
  };
}
