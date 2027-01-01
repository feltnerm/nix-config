# Flake-parts options for the fleet theme and the `configs/` layout.
{ lib, ... }:
{
  options.feltnerm = {
    theme = lib.mkOption {
      description = "Global default theme for Home Manager profiles.";
      type = lib.types.str;
      default = "catppuccin-mocha";
      example = "gruvbox-dark-hard";
    };

    conventions = {
      configsPath = lib.mkOption {
        description = "Base path to the configurations directory.";
        type = lib.types.path;
        default = ../../configs;
        example = lib.literalExpression "./my-configs";
      };

      homeConfigsDirName = lib.mkOption {
        description = "Directory for shared Home Manager profiles under configsPath.";
        type = lib.types.str;
        default = "home";
        example = "profiles";
      };
    };
  };
}
