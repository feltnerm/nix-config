{
  config,
  den,
  inputs,
  lib,
  ...
}:
let
  denTheme = config.feltnerm.theme;
in
{
  # The theming defaults still apply to every Den home; the upstream module
  # is supplied here so convention files no longer have to import it.
  den.aspects.home-theme.homeManager.imports = [
    inputs.stylix.homeModules.stylix
    ../../home-manager/theme/default.nix
    { feltnerm.theme = lib.mkDefault denTheme; }
  ];

  den.default.includes = [ den.aspects.home-theme ];
}
