{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./fonts.nix
    ./defaults.nix
  ];

  # Preserve the option for consumers of nixosModules.default. The native
  # service defaults above also apply when consumers enable services directly.
  options.feltnerm.gui.enable = lib.mkEnableOption "GUI stack (Hyprland + greetd + terminal)";

  config = lib.mkIf config.feltnerm.gui.enable (import ./desktop.nix { inherit lib pkgs; });
}
