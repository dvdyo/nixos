{
  inputs,
  lib,
  ...
}:
let
  flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
in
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
      # Never honor untrusted nixConfig from remote flakes; keep trusted-users
      # restricted to root (default) and declare extra caches statically if needed.
      accept-flake-config = false;
      flake-registry = "";
    };

    # Pin local `nix` registry and NIX_PATH to this flake's locked inputs
    registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
    nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;

    optimise.automatic = true;
  };
}
