{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ../features/yubikey/home-manager.nix {
      enabled = config: config.feltnerm.enable && config.feltnerm.yubikey.enable;
    })
  ];
}
