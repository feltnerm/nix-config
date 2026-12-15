{ config, lib, ... }:
{
  options.feltnerm.bluetooth.enable = lib.mkEnableOption "bluetooth support";

  # Preserve the option for consumers of nixosModules.default.
  config = lib.mkIf config.feltnerm.bluetooth.enable (import ./nixos.nix { inherit lib; });
}
