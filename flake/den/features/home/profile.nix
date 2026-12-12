{
  # These opt-ins are independent of the shell, developer, and hardware aspects.
  den.aspects.home-git-tools.homeManager.imports = [ ../../../../modules/home-manager/git-tools.nix ];
  den.aspects.home-gpg.homeManager.imports = [ ../../../../modules/home-manager/gpg-defaults.nix ];
  den.aspects.home-editorconfig.homeManager.imports = [
    ../../../../modules/home-manager/editorconfig-defaults.nix
  ];
}
