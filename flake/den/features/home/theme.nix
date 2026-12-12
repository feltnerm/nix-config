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
    (lib.modules.importApply ../../../../modules/home-manager/theme-option.nix {
      defaultTheme = config.feltnerm.theme;
    })
    ../../../../modules/home-manager/stylix-config.nix
  ];
  # The shared editor settings and developer module expect these options even
  # on profiles that do not enable the editor.
  den.default.homeManager.imports = [ inputs.nixvim.homeModules.nixvim ];

  den.default.includes = [ den.aspects.home-theme ];

  den.aspects.home-editor.homeManager = {
    programs.nixvim = _: {
      config = {
        enable = true;
        nixpkgs.source = inputs.nixvim.inputs.nixpkgs;
      };
    };
  };
}
