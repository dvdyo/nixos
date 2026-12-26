{
  coreutils,
  gnused,
  grim,
  libnotify,
  slurp,
  tesseract,
  wl-clipboard,
  writeShellApplication,
}:
writeShellApplication {
  name = "ocr-screenshot";
  runtimeInputs = [
    coreutils
    gnused
    grim
    libnotify
    slurp
    tesseract
    wl-clipboard
  ];
  text = ''
    region="$(slurp)" || exit 0
    [ -n "$region" ] || exit 0

    content="$(grim -g "$region" - | \
      tesseract - stdout \
      --oem 1 \
      --psm 6 \
      -c load_system_dawg=1 \
      -c load_freq_dawg=1 \
      -c tessedit_char_blacklist="¦"
    )"

    # Exit silently if OCR returned nothing
    [ -n "$content" ] || exit 0

    printf "%s" "$content" | wl-copy

    escape() {
      sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
    }

    preview="$(printf "%s" "$content" | cut -c1-200 | escape)"

    notify-send \
      -h int:transient:1 \
      -h string:markup-body:1 \
      "OCR copied" \
      "<tt>$preview</tt>"
  '';
}
