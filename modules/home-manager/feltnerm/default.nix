{ config, lib, ... }:
{
  imports = [
    ./developer.nix
    ./editor.nix
    ./shell-tools.nix
  ];

  # Preserve the full profile toggle for consumers of homeModules.default.
  config = lib.mkIf config.feltnerm.enable (
    lib.mkMerge [
      (import ../../features/git-tools/home-manager.nix { inherit lib; })
      (import ../../features/gpg/home-manager.nix { inherit lib; })
      (import ../../features/editorconfig/home-manager.nix { inherit lib; })
      {
        programs.home-manager.enable = lib.mkDefault true;
        programs.ssh.enable = lib.mkDefault true;
      }
    ]
  );
}
