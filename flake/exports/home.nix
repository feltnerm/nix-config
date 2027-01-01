/**
  home-manager
*/
{ inputs, ... }:
{
  imports = [
    inputs.home-manager.flakeModules.default
  ];

  flake.homeModules = {
    default = ../../modules/home-manager;
  };

  # Preferred name; `homeModules` is kept as an alias for existing consumers.
  flake.homeManagerModules = {
    default = ../../modules/home-manager;
  };
}
