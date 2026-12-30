{ lib, ... }:
{
  programs = {
    gh.enable = lib.mkDefault true;
    git.enable = lib.mkDefault true;
    jujutsu.enable = lib.mkDefault true;
  };
}
