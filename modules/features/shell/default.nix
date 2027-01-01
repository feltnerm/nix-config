{
  den,
  ...
}:
{
  # The account-only aspect lives alongside the shell feature.
  imports = [ ./accounts.nix ];

  den.aspects.shell.profile = {
    homeManager.imports = [ ../../home-manager/shell.nix ];
    # `unrar` (installed by the shell module) is unfree; allow just that
    # package where the shell is selected instead of a blanket `allowUnfree`.
    includes = [ (den.batteries.unfree [ "unrar" ]) ];
  };
}
