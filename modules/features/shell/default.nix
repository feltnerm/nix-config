{
  # The account-only aspect lives alongside the shell feature.
  imports = [ ./accounts.nix ];

  den.aspects.home-shell.homeManager.imports = [ ../../home-manager/shell.nix ];
}
