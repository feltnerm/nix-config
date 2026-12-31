{ config, lib, ... }:
let
  cfg = config.feltnerm.home.gui;
in
{
  options.feltnerm.home.gui = {
    enable = lib.mkEnableOption "GUI home environment (Hyprland + Firefox + terminal)";
  };

  # Preserve the legacy toggle for consumers of homeModules.default.
  config = lib.mkIf cfg.enable (import ./enable.nix);
}
