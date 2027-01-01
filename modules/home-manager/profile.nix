{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    (import ./git/tools.nix { inherit lib; })
    (import ./shell.nix { inherit config lib pkgs; })
  ];

  programs.home-manager.enable = lib.mkDefault true;
  programs.ssh.enable = lib.mkDefault true;
  programs.nixvim.enable = lib.mkDefault true;
  programs.gpg.enable = lib.mkDefault true;
  editorconfig.enable = lib.mkDefault true;
}
