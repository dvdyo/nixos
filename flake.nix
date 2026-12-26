{
  description = "DVD's NixOS Configuration (v2)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hjem-impure = {
      url = "github:Rexcrazy804/hjem-impure";
      inputs.nixpkgs.follows = "";
      inputs.hjem.follows = "";
    };
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = [
        ./hosts
        ./pkgs
      ];

      flake = {
        checks.x86_64-linux.fa507nur = self.nixosConfigurations.fa507nur.config.system.build.toplevel;

        templates = {
          wifi-toys = {
            path = ./templates/wifi-toys;
            description = "Wi-Fi & password auditing devShell";
          };
        };
      };

      perSystem =
        { pkgs, ... }:
        {
          formatter = pkgs.nixfmt;

          checks = {
            statix = pkgs.runCommandLocal "check-statix" { } ''
              ${pkgs.lib.getExe pkgs.statix} check ${self}
              touch $out
            '';
            deadnix = pkgs.runCommandLocal "check-deadnix" { } ''
              ${pkgs.lib.getExe pkgs.deadnix} --fail ${self}
              touch $out
            '';
            formatting = pkgs.runCommandLocal "check-formatting" { } ''
              find ${self} -name '*.nix' -exec ${pkgs.lib.getExe pkgs.nixfmt} --check {} +
              touch $out
            '';
          };

          devShells.default = pkgs.mkShell {
            packages = [
              pkgs.nixd
              pkgs.nixfmt
              pkgs.statix
              pkgs.deadnix
            ];
          };
        };
    };
}
