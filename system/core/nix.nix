{
  inputs,
  lib,
  ...
}:
{
  nixpkgs.config.allowUnfree = lib.mkDefault true;

  nix = {
    channel.enable = false;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Preserve nix-direnv / devShell GC roots across nix-collect-garbage
      keep-outputs = true;
      keep-derivations = true;
      flake-registry = "";
    };

    registry.nixpkgs.flake = inputs.nixpkgs;
    nixPath = [ "nixpkgs=flake:nixpkgs" ];

    optimise.automatic = true;
  };
}
