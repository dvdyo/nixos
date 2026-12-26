{
  fuzzel,
  gtklock,
  lib,
  libnotify,
  makeDesktopItem,
  niri,
  symlinkJoin,
  systemd,
  writeShellApplication,
}:
let
  mkPowerAction =
    {
      name,
      desktopName,
      comment,
      icon,
      cmd,
      runtimeInputs,
      prompt ? null,
      captureErr ? true,
    }:
    let
      bin = writeShellApplication {
        inherit name;
        runtimeInputs = [ libnotify ] ++ lib.optionals (prompt != null) [ fuzzel ] ++ runtimeInputs;
        text = ''
          ${
            lib.optionalString (prompt != null) ''
              ans=$(printf 'No\nYes\n' | fuzzel --dmenu --lines=2 --width=30 --prompt ${lib.escapeShellArg "${prompt}? "}) || exit 0
              [ "$ans" = "Yes" ] || exit 0
            ''
          }${
            if captureErr then
              ''
                if ! err=$(${cmd} 2>&1); then
                  msg="${desktopName} failed''${err:+: $err}"
                  msg=''${msg//&/'&amp;'}
                  msg=''${msg//</'&lt;'}
                  msg=''${msg//>/'&gt;'}
                  notify-send -u critical -- "Power menu" "$msg" || true
                  exit 1
                fi
              ''
            else
              ''
                if ! ${cmd}; then
                  notify-send -u critical -- "Power menu" "${desktopName} failed" || true
                  exit 1
                fi
              ''
          }
        '';
      };
      desktopItem = makeDesktopItem {
        inherit
          name
          desktopName
          comment
          icon
          ;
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

  actions = [
    {
      name = "power-off";
      desktopName = "Power Off";
      comment = "Shut down the system";
      icon = "system-shutdown";
      prompt = "Power off";
      cmd = "systemctl poweroff";
      runtimeInputs = [ systemd ];
    }
    {
      name = "power-reboot";
      desktopName = "Reboot";
      comment = "Restart the system";
      icon = "system-reboot";
      prompt = "Reboot";
      cmd = "systemctl reboot";
      runtimeInputs = [ systemd ];
    }
    {
      name = "power-soft-reboot";
      desktopName = "Soft Reboot";
      comment = "Restart userspace without firmware reinit";
      icon = "system-reboot";
      prompt = "Soft reboot";
      cmd = "systemctl soft-reboot";
      runtimeInputs = [ systemd ];
    }
    {
      name = "power-reboot-uefi";
      desktopName = "Reboot to UEFI";
      comment = "Restart into UEFI firmware setup";
      icon = "system-reboot";
      prompt = "Reboot to UEFI";
      cmd = "systemctl reboot --firmware-setup";
      runtimeInputs = [ systemd ];
    }
    {
      name = "power-lock";
      desktopName = "Lock";
      comment = "Lock the screen";
      icon = "system-lock-screen";
      cmd = "gtklock -d";
      captureErr = false; # Daemonizing locker keeps stdout/stderr open under $()
      runtimeInputs = [ gtklock ];
    }
    {
      name = "power-logout";
      desktopName = "Log Out";
      comment = "End the current session";
      icon = "system-log-out";
      prompt = "Log out";
      cmd = "niri msg action quit --skip-confirmation";
      runtimeInputs = [ niri ];
    }
  ];
in
symlinkJoin {
  name = "power-menu";
  paths = lib.concatMap mkPowerAction actions;
  meta.platforms = lib.platforms.linux;
}
