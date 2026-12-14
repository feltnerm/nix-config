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
      (import ../git-tools.nix { inherit lib; })
      (import ../gpg-defaults.nix { inherit lib; })
      (import ../editorconfig-defaults.nix { inherit lib; })
      {
        programs.home-manager.enable = lib.mkDefault true;
        programs.ssh.enable = lib.mkDefault true;
      }
    ]
  );
}
