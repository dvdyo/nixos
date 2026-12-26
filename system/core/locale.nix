{ lib, ... }:
{
  time.timeZone = lib.mkDefault "Europe/Kyiv";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
}
