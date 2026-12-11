{ config, lib, ... }:
{
  options.feltnerm.kanata.enable = lib.mkEnableOption "kanata keyboard remapper with default config";

  # Preserve the option for consumers of nixosModules.default.
  config = lib.mkIf config.feltnerm.kanata.enable (import ./kanata/config.nix);
}
