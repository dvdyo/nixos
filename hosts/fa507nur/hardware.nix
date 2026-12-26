{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
let
  asusBatteryLimit = pkgs.writeShellScript "asus-battery-charge-limit" ''
    for b in /sys/class/power_supply/BAT*/charge_control_end_threshold; do
      if [ -w "$b" ]; then
        echo 80 > "$b"
      fi
    done
  '';
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot = {
    initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "usb_storage"
      "sd_mod"
    ];
    kernelModules = [ "kvm-amd" ];
    blacklistedKernelModules = [ "thunderbolt" ];
    kernel.sysctl."vm.swappiness" = 10;
  };

  hardware = {
    cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    # Discrete NVIDIA only (no iGPU)
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      open = true;
      nvidiaSettings = false;
    };

    bluetooth = {
      enable = true;
      powerOnBoot = false;
    };
  };

  services = {
    xserver.videoDrivers = [ "nvidia" ];

    # Cap battery charge at 80% (handles both BAT* and asus-nb-wmi probe orders)
    # and set static keyboard RGB (#441E0B).
    udev.extraRules = ''
      ACTION=="add|change", SUBSYSTEM=="power_supply", KERNEL=="BAT*", TEST=="charge_control_end_threshold", ATTR{charge_control_end_threshold}="80"
      ACTION=="bind", SUBSYSTEM=="platform", KERNEL=="asus-nb-wmi", RUN+="${asusBatteryLimit}"
      ACTION=="add|change", SUBSYSTEM=="leds", KERNEL=="asus::kbd_backlight", TEST=="kbd_rgb_mode", ATTR{kbd_rgb_mode}="0 0 68 30 11 1"
    '';

    # Disable lid suspend (host never sleeps/hibernates)
    logind.settings.Login.HandleLidSwitch = "ignore";
  };

  environment = {
    systemPackages = [ pkgs.ryzenadj ];
    sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      NVD_BACKEND = "direct";
    };
  };

  systemd = {
    targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };

    services.ryzen-temp-cap = {
      description = "Cap Ryzen CPU Tctl at 87C";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${lib.getExe pkgs.ryzenadj} --tctl-temp=87";
      };
    };
  };
}
