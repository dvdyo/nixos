{
  description = "DVD's NixOS Configuration";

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
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = [
        ./hosts
        ./pkgs
      ];

      flake.templates.wifi-toys = {
        path = ./templates/wifi-toys;
        description = "Wi-Fi & password auditing devShell";
      };

      perSystem =
        { pkgs, ... }:
        let
          inherit (pkgs) lib;
          nixSrc = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.fileFilter (file: file.hasExt "nix") ./.;
          };
        in
        {
          formatter = pkgs.nixfmt-tree;

          checks = {
            statix = pkgs.runCommandLocal "check-statix" { } ''
              ${lib.getExe pkgs.statix} check ${nixSrc}
              touch $out
            '';
            deadnix = pkgs.runCommandLocal "check-deadnix" { } ''
              ${lib.getExe pkgs.deadnix} --fail ${nixSrc}
              touch $out
            '';
            formatting = pkgs.runCommandLocal "check-formatting" { } ''
              find ${nixSrc} -name '*.nix' -exec ${lib.getExe pkgs.nixfmt} --check {} +
              touch $out
            '';
          };

          devShells.default = pkgs.mkShellNoCC {
            packages = [
              pkgs.nixd
              pkgs.nixfmt
              pkgs.nixfmt-tree
              pkgs.statix
              pkgs.deadnix
            ];
          };
        };
    };
}
