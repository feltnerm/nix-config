{ lib, ... }:
{
  # Independent opt-in: GPG defaults.
  den.aspects.home-gpg.homeManager.programs.gpg.enable = lib.mkDefault true;
}
