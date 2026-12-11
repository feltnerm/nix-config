{ inputs, ... }:
{
  imports = [
    inputs.nixvim.homeModules.nixvim
    inputs.stylix.homeModules.stylix
  ];
  home.stateVersion = "25.05";
  stylix.enable = false;
  home.sessionVariables.DEN_SHARED_HOME = "shared-fallback";
}
