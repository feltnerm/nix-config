{
  inputs,
  ...
}:
{
  # The shared editor settings and developer module expect these options even
  # on profiles that do not enable the editor.
  den.default.homeManager.imports = [ inputs.nixvim.homeModules.nixvim ];

  den.aspects.home-editor.homeManager = {
    programs.nixvim = _: {
      config = {
        enable = true;
        nixpkgs.source = inputs.nixvim.inputs.nixpkgs;
      };
    };
  };
}
