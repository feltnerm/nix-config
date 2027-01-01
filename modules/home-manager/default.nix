{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./base.nix
    ./theme
  ];

  config.stylix.base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
}
