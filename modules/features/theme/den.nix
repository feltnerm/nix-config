{
  config,
  den,
  inputs,
  lib,
  ...
}:
{
  # The theming defaults still apply to every Den home; the upstream module
  # is supplied here so convention files no longer have to import it.
  den.aspects.home-theme.homeManager.imports = [
    inputs.stylix.homeModules.stylix
    (lib.modules.importApply ./option.nix {
      defaultTheme = config.feltnerm.theme;
    })
    ./home-manager.nix
  ];

  den.default.includes = [ den.aspects.home-theme ];
}
