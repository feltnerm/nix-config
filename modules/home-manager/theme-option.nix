{ defaultTheme }:
{ lib, ... }:
{
  options.feltnerm.theme = lib.mkOption {
    description = "Default theme name for Home Manager profiles.";
    type = lib.types.str;
    default = defaultTheme;
    example = "catppuccin-mocha";
  };
}
