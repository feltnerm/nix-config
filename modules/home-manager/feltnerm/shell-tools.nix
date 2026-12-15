{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Preserve the shell and tools bundle for consumers of homeModules.default.
  config = lib.mkIf config.feltnerm.enable (
    import ../../features/shell/home-manager.nix { inherit config lib pkgs; }
  );
}
