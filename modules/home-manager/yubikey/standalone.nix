{ config, lib, ... }:
{
  imports = [ ./default.nix ];

  # Public compatibility boundary: the full `feltnerm` profile toggle still
  # gates YubiKey for consumers of `homeModules.default`, even when
  # `feltnerm.yubikey.enable` is set. Den selects the `home-yubikey` aspect and
  # relies on the option alone.
  config.feltnerm.yubikey.enable = lib.mkIf (!config.feltnerm.enable) (lib.mkForce false);
}
