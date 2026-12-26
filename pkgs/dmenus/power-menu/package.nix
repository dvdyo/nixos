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
  mkPowerScript =
    {
      name,
      scriptFile,
      extraRuntimeInputs ? [ ],
      withLib ? true,
    }:
    writeShellApplication {
      inherit name;
      runtimeInputs = [ libnotify ] ++ lib.optionals withLib [ fuzzel ] ++ extraRuntimeInputs;
      text = lib.concatMapStrings (f: builtins.readFile f + "\n") (
        lib.optional withLib ./lib.sh ++ [ scriptFile ]
      );
    };

  mkPowerDesktopItem =
    name: desktopName: comment: icon: pkg:
    makeDesktopItem {
      inherit
        name
        desktopName
        comment
        icon
        ;
      exec = lib.getExe pkg;
      terminal = false;
      categories = [
        "System"
        "Utility"
      ];
      noDisplay = false;
    };

  poweroff = mkPowerScript {
    name = "power-off";
    scriptFile = ./poweroff.sh;
    extraRuntimeInputs = [ systemd ];
  };
  reboot = mkPowerScript {
    name = "power-reboot";
    scriptFile = ./reboot.sh;
    extraRuntimeInputs = [ systemd ];
  };
  softReboot = mkPowerScript {
    name = "power-soft-reboot";
    scriptFile = ./soft-reboot.sh;
    extraRuntimeInputs = [ systemd ];
  };
  rebootUefi = mkPowerScript {
    name = "power-reboot-uefi";
    scriptFile = ./reboot-uefi.sh;
    extraRuntimeInputs = [ systemd ];
  };
  lock = mkPowerScript {
    name = "power-lock";
    scriptFile = ./lock.sh;
    extraRuntimeInputs = [ gtklock ];
    withLib = false;
  };
  logout = mkPowerScript {
    name = "power-logout";
    scriptFile = ./logout.sh;
    extraRuntimeInputs = [ niri ];
  };
in
symlinkJoin {
  name = "power-menu";
  paths = [
    poweroff
    reboot
    softReboot
    rebootUefi
    lock
    logout
    (mkPowerDesktopItem "power-off" "Power Off" "Shut down the system" "system-shutdown" poweroff)
    (mkPowerDesktopItem "power-reboot" "Reboot" "Restart the system" "system-reboot" reboot)
    (mkPowerDesktopItem "power-soft-reboot" "Soft Reboot" "Restart userspace without firmware reinit"
      "system-reboot"
      softReboot
    )
    (mkPowerDesktopItem "power-reboot-uefi" "Reboot to UEFI" "Restart into UEFI firmware setup"
      "system-reboot"
      rebootUefi
    )
    (mkPowerDesktopItem "power-lock" "Lock" "Lock the screen" "system-lock-screen" lock)
    (mkPowerDesktopItem "power-logout" "Log Out" "End the current session" "system-log-out" logout)
  ];
}
