{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ./default.nix {
      enabled = config: config.feltnerm.enable && config.feltnerm.yubikey.enable;
    })
  ];
}
