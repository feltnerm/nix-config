{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.feltnerm;
in
{
  options.feltnerm.theme = lib.mkOption {
    description = "Theme name for Home Manager profiles.";
    type = lib.types.str;
    default = "gruvbox-dark-hard";
    example = "catppuccin-mocha";
  };

  config = {
    stylix = {
      enable = lib.mkDefault true;
      base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/${cfg.theme}.yaml";
      polarity = lib.mkDefault "dark";
      fonts = {
        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font Mono";
        };
      };
    };
  };
}
