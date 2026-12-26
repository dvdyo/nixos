{
  pkgs,
  self,
  ...
}:
let
  localPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  environment.systemPackages = [
    pkgs.grim
    pkgs.slurp
    pkgs.satty
    localPkgs.ocr-screenshot
  ];
}
