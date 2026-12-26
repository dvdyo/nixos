{
  description = "Wi-Fi & password auditing devShell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.aircrack-ng
              (pkgs.airgeddon.override { supportHashCracking = true; })
              pkgs.bully
              pkgs.crunch
              pkgs.hashcat
              pkgs.hashcat-utils
              pkgs.hcxdumptool
              pkgs.hcxtools
              pkgs.pixiewps
            ];
          };
        }
      );
    };
}
