{ config, lib, ... }:
let
  cfg = config.feltnerm.home.gui;
in
{
  options.feltnerm.home.gui = {
    enable = lib.mkEnableOption "GUI home environment (Hyprland + Firefox + terminal)";
    firefoxProfiles = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ config.home.username ];
      description = "Firefox profiles for stylix integration";
    };
  };

  # Preserve the legacy toggle for consumers of homeModules.default.
  config = lib.mkIf cfg.enable (import ./home-manager.nix);
}
