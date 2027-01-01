{
  lib,
  feltnermTheme,
  ...
}:
{
  imports = [
    ./feltnerm
    ./base.nix
    ./desktop
    ./theme
    ./developer/default.nix
    ./yubikey/standalone.nix

    # Default the legacy `feltnermTheme` special arg so plain imports work when
    # it is not supplied. `extraSpecialArgs` still take precedence.
    { _module.args.feltnermTheme = lib.mkDefault null; }
  ];

  config.feltnerm.theme = lib.mkIf (feltnermTheme != null) (lib.mkDefault feltnermTheme);
}
