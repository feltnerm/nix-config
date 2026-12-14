{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ./yubikey-config.nix {
      enabled = config: config.feltnerm.enable && config.feltnerm.yubikey.enable;
    })
  ];
}
