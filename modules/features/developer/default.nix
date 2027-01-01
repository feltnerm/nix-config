{ den, ... }:
{
  den.aspects.developer = {
    includes = [ den.aspects.editor ];
    homeManager.imports = [ ../../home-manager/developer/default.nix ];

    # Optional tooling for the developer setup, not another copy of it.
    ai.homeManager.imports = [ ../../home-manager/developer/ai/addon.nix ];
  };
}
