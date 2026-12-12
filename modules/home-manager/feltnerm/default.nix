{ config, lib, ... }:
{
  imports = [
    ./developer.nix
    ./shell-tools.nix
  ];

  # These defaults are still part of the legacy profile until their own ports.
  config = lib.mkIf config.feltnerm.enable {
    editorconfig.enable = lib.mkDefault true;
    programs = {
      gh.enable = lib.mkDefault true;
      git.enable = lib.mkDefault true;
      gpg.enable = lib.mkDefault true;
      home-manager.enable = lib.mkDefault true;
      jujutsu.enable = lib.mkDefault true;
      nixvim.enable = lib.mkDefault true;
      ssh.enable = lib.mkDefault true;
    };
  };
}
