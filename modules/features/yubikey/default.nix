{ lib, ... }:
{
  # The module is always imported so `feltnerm.yubikey.enable` exists for every
  # Den home. The aspect turns it on as an overridable default; the public
  # bundle keeps its legacy `feltnerm.enable` gate in yubikey/standalone.nix.
  den.default.homeManager.imports = [ ../../home-manager/yubikey/default.nix ];

  den.aspects.home-yubikey.homeManager.feltnerm.yubikey.enable = lib.mkDefault true;
}
