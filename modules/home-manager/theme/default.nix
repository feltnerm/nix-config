{
  lib,
  pkgs,
  ...
}:
{
  stylix = {
    enable = lib.mkDefault true;
    polarity = lib.mkDefault "dark";
    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font Mono";
      };
    };
  };
}
