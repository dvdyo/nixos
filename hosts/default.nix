{
  inputs,
  self,
  ...
}:
let
  myLib = import ../lib { inherit (inputs.nixpkgs) lib; };

  mkHost =
    hostDir:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs self myLib;
      };
      modules = [
        ../modules/user.nix
        ../modules/disko-btrfs.nix
        hostDir
      ];
    };
in
{
  flake.nixosConfigurations = {
    fa507nur = mkHost ./fa507nur;
  };
}
