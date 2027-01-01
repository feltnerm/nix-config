{
  den,
  ...
}:
{
  # The account-only aspect lives alongside the shell feature.
  imports = [ ./accounts.nix ];

  # Everyday shell: prompt, history, keybindings, aliases, and the tools worth
  # having on any machine you log into.
  den.aspects.shell.default.homeManager.imports = [ ../../home-manager/shell/default.nix ];

  # The full toolkit, composed on top of the everyday shell.
  den.aspects.shell.full = {
    includes = [
      den.aspects.shell.default
      # `unrar` (installed by the full toolkit) is unfree; allow just that
      # package where the full shell is selected instead of a blanket
      # `allowUnfree`.
      (den.batteries.unfree [ "unrar" ])
    ];
    homeManager.imports = [ ../../home-manager/shell/extras.nix ];
  };
}
