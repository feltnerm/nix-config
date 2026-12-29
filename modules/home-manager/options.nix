{
  lib,
  feltnermTheme ? null,
  ...
}:
{
  imports = [
    (lib.modules.importApply ../features/theme/option.nix {
      defaultTheme = if feltnermTheme != null then feltnermTheme else "gruvbox-dark-hard";
    })
  ];

  options.feltnerm.enable = lib.mkEnableOption "feltnerm";
}
