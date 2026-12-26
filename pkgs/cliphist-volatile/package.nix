{
  cliphist,
  makeWrapper,
  symlinkJoin,
}:
# Default cliphist to volatile tmpfs ($XDG_RUNTIME_DIR/cliphist.db) so clipboard
# history is cleared on logout/reboot instead of persisting plaintext on disk.
symlinkJoin {
  name = "cliphist-volatile";
  paths = [ cliphist ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    wrapProgram "$out/bin/cliphist" \
      --run 'if [ -z "''${CLIPHIST_DB_PATH:-}" ] && [ -n "''${XDG_RUNTIME_DIR:-}" ]; then export CLIPHIST_DB_PATH="$XDG_RUNTIME_DIR/cliphist.db"; fi'
  '';
  meta.mainProgram = "cliphist";
}
