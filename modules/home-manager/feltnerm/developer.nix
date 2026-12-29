{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ../../features/developer/home-manager.nix {
      enableDeveloper = config: config.feltnerm.developer.enable;
      enableAI = config: config.feltnerm.developer.ai.enable;
    })
  ];
}
