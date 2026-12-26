{
  description = "Wi-Fi & password auditing devShell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          # WPA auditing
          pkgs.aircrack-ng
          pkgs.airgeddon
          pkgs.bully
          pkgs.hcxtools
          pkgs.hcxdumptool
          pkgs.pixiewps
          # Password auditing
          pkgs.crunch
          pkgs.hashcat
          pkgs.hashcat-utils
        ];
      };
    };
}
