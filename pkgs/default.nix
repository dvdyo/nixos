{
  perSystem =
    { pkgs, ... }:
    {
      packages = {
        cliphist-volatile = pkgs.callPackage ./cliphist-volatile/package.nix { };
        ocr-screenshot = pkgs.callPackage ./ocr-screenshot/package.nix { };
        audio-menu = pkgs.callPackage ./dmenus/audio-menu/package.nix { };
        bluetooth-menu = pkgs.callPackage ./dmenus/bluetooth-menu/package.nix { };
        keepass-menu = pkgs.callPackage ./dmenus/keepass-menu/package.nix { };
        nh-search = pkgs.callPackage ./dmenus/nh-search/package.nix { };
        power-menu = pkgs.callPackage ./dmenus/power-menu/package.nix { };
        tailscale-menu = pkgs.callPackage ./dmenus/tailscale-menu/package.nix { };
        vm-menu = pkgs.callPackage ./dmenus/vm-menu/package.nix { };
      };
    };
}
