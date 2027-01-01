{
  pkgs,
  lib,
  ...
}:
{
  home.packages = [
    pkgs.yubikey-manager
    pkgs.yubikey-personalization
  ]
  ++ lib.optional (pkgs ? libsk-libfido2) pkgs.libsk-libfido2;
}
