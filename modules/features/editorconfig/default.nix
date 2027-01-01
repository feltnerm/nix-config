{ lib, ... }:
{
  # Independent opt-in: shared editorconfig defaults.
  den.aspects.home-editorconfig.homeManager.editorconfig.enable = lib.mkDefault true;
}
