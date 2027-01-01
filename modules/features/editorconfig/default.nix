{ lib, ... }:
{
  # Independent opt-in: shared editorconfig defaults.
  den.aspects.editorconfig.homeManager.editorconfig.enable = lib.mkDefault true;
}
