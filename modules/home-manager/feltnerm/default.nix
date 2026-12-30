{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.feltnerm.enable = lib.mkEnableOption "feltnerm";

  # Preserve the full profile toggle for consumers of homeModules.default.
  config = lib.mkIf config.feltnerm.enable (
    lib.mkMerge [
      (import ../git/tools.nix { inherit lib; })
      (import ../shell.nix { inherit config lib pkgs; })
      {
        programs.home-manager.enable = lib.mkDefault true;
        programs.ssh.enable = lib.mkDefault true;
        programs.nixvim.enable = lib.mkDefault true;
        programs.gpg.enable = lib.mkDefault true;
        editorconfig.enable = lib.mkDefault true;
      }
    ]
  );
}
