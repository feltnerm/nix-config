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
        default = ../../../configs;
        example = lib.literalExpression "./my-configs";
      };

      homeConfigsDirName = lib.mkOption {
        description = "Directory for shared home configurations under configsPath.";
        type = lib.types.str;
        default = "home";
        example = "home-manager";
      };

      userConfigsDirName = lib.mkOption {
        description = "Directory for OS user modules under configsPath/<class>/<host>.";
        type = lib.types.str;
        default = "user";
        example = "users";
      };

      userHomeConfigsDirName = lib.mkOption {
        description = "Directory for integrated Home Manager modules under configsPath/<class>/<host>.";
        type = lib.types.str;
        default = "home";
        example = "profiles";
      };
    };
  };
}
