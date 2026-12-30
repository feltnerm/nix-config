{ lib, ... }:
{
  den.default.homeManager.imports = [ ../../home-manager/developer/default.nix ];

  # Selecting the aspect enables the developer/AI options for that home. The
  # module declares its options even on unselected homes and gates on config.
  den.aspects.home-developer.homeManager.feltnerm.developer.enable = lib.mkDefault true;
  den.aspects.home-ai.homeManager.feltnerm.developer.ai.enable = lib.mkDefault true;
}
