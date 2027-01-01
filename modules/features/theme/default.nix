{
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
    ../../home-manager/theme/default.nix
    ({ pkgs, ... }: {
      stylix.base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
    })
  ];

  den.default.includes = [ den.aspects.home-theme ];
}
