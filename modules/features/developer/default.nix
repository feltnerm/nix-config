{ den, lib, ... }:
{
  den.aspects.developer = {
    includes = [ den.aspects.editor ];

    homeManager = {
      imports = [
        # Configured Git, GitHub CLI, and Jujutsu.
        ../../home-manager/git/tools.nix
        ../../home-manager/developer/default.nix
      ];
      # Shared project formatting defaults. The module is imported by the Home
      # Manager base and is a no-op until this enables it.
      editorconfig.enable = lib.mkDefault true;
    };

    # Optional tooling for the developer setup, not another copy of it.
    ai.homeManager.imports = [ ../../home-manager/developer/ai/addon.nix ];
  };
}
