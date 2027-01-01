{ lib, ... }:
{
  den.default.homeManager.imports = [
    (lib.modules.importApply ../../home-manager/yubikey/default.nix {
      enabled = config: config._module.args.feltnermHomeYubikey or false;
    })
  ];

  den.aspects.home-yubikey.homeManager._module.args.feltnermHomeYubikey = true;
}
