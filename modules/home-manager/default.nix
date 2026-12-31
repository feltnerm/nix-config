{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./feltnerm
    ./base.nix
    ./desktop
    ./theme
    ./developer/default.nix
    ./yubikey/standalone.nix
  ];

  config.stylix.base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
}
