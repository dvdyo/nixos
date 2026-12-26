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
      --run 'if [ -z "''${CLIPHIST_DB_PATH:-}" ]; then
        if [ -n "''${XDG_RUNTIME_DIR:-}" ]; then
          export CLIPHIST_DB_PATH="$XDG_RUNTIME_DIR/cliphist.db"
        elif [ -n "''${UID:-}" ] && [ -d "/run/user/$UID" ] && [ -O "/run/user/$UID" ]; then
          export CLIPHIST_DB_PATH="/run/user/$UID/cliphist.db"
        else
          printf "cliphist-volatile: XDG_RUNTIME_DIR is unset; refusing persistent fallback\n" >&2
          exit 1
        fi
      fi'
  '';
  meta = cliphist.meta // {
    mainProgram = "cliphist";
  };
}
