# codemonkey host declaration. Native settings live in ./default.nix; hardware
# and account overrides stay in their own files.
{
  den,
  inputs,
  lib,
  ...
}:
{
  system = "x86_64-linux";
  includes = [
    { nixos.imports = [ inputs.disko.nixosModules.disko ]; }
    den.aspects.kanata
    den.aspects.desktop
  ];
  users.mark = {
    home = { };
    includes = [
      den.aspects.zsh-account
      den.aspects.desktop
      { homeManager.feltnerm.theme = lib.mkForce "catppuccin-mocha"; }
    ];
  };
}
