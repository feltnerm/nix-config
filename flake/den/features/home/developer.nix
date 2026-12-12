{ lib, ... }:
{
  den.default.homeManager.imports = [
    (lib.modules.importApply ../../../../modules/home-manager/feltnerm/developer-config.nix {
      enableDeveloper = config: config._module.args.feltnermHomeDeveloper or false;
      enableAI = config: config._module.args.feltnermHomeAI or false;
    })
  ];

  # The shared modules declare settings even on unselected homes. These args
  # are private, per-home activation markers; the plain export uses its flags.
  den.aspects.home-developer.homeManager._module.args.feltnermHomeDeveloper = true;
  den.aspects.home-ai.homeManager._module.args.feltnermHomeAI = true;
}
