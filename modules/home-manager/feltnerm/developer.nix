{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ./developer-config.nix {
      enableDeveloper = config: config.feltnerm.developer.enable;
      enableAI = config: config.feltnerm.developer.ai.enable;
    })
  ];
}
