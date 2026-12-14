{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.feltnerm.laptop.enable = lib.mkEnableOption "laptop power management and utilities";

  # Preserve the option for consumers of nixosModules.default.
  config = lib.mkIf config.feltnerm.laptop.enable (import ./laptop/config.nix { inherit lib pkgs; });
}
