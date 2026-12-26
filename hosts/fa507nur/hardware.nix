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
      [ -w "$b" ] && echo 80 > "$b"
    done
  '';
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # CPU & Kernel
  boot = {
    initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "usb_storage"
      "sd_mod"
    ];
    kernelModules = [
      "kvm-amd"
      "msr" # Required by ryzenadj at runtime
    ];
    blacklistedKernelModules = [ "thunderbolt" ];
    kernel.sysctl."vm.swappiness" = 10;
  };

  hardware = {
    cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    # Graphics (NVIDIA discrete only - no iGPU)
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = [ pkgs.nvidia-vaapi-driver ];
    };

    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = false;
      open = true;
      nvidiaSettings = true;
    };

    bluetooth = {
      enable = true;
      powerOnBoot = false;
    };
  };

  services = {
    xserver.videoDrivers = [ "nvidia" ];

    # ASUS TUF FA507NUR defaults via udev (replaces asusd/asusctl & boot sleep loop):
    # - Battery charge cap at 80% (covers both BAT* and asus-nb-wmi probe orders)
    # - Static Gruvbox amber-brown keyboard RGB (#441E0B)
    udev.extraRules = ''
      ACTION=="add|change", SUBSYSTEM=="power_supply", KERNEL=="BAT*", TEST=="charge_control_end_threshold", ATTR{charge_control_end_threshold}="80"
      ACTION=="bind", SUBSYSTEM=="platform", KERNEL=="asus-nb-wmi", RUN+="${asusBatteryLimit}"
      ACTION=="add|change", SUBSYSTEM=="leds", KERNEL=="asus::kbd_backlight", TEST=="kbd_rgb_mode", ATTR{kbd_rgb_mode}="0 0 68 30 11 1"
    '';

    # Power & Lid behavior (intentionally no sleep/suspend/hibernate on this host)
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

    # CPU thermal cap (87C Tctl)
    services.ryzen-temp-cap = {
      description = "Cap Ryzen CPU Tctl at 87C";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe pkgs.ryzenadj} --tctl-temp=87";
      };
    };
  };
}
