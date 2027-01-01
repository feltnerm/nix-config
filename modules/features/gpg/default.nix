{ lib, ... }:
{
  # Independent opt-in: GPG defaults.
  den.aspects.gpg.homeManager.programs.gpg.enable = lib.mkDefault true;
}
