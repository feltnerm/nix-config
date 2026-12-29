# Which bundles codemonkey selects for the system and for `mark`'s home.
# Native settings live in ./default.nix; hardware and account overrides stay in
# their own files. The host name is declared in flake/den/inventory.nix.
{
  den,
  inputs,
  lib,
  ...
}:
let
  markHome = import ../../home/mark/selection.nix { inherit den; };
in
{
  includes = [
    { nixos.imports = [ inputs.disko.nixosModules.disko ]; }
    den.aspects.kanata
    den.aspects.desktop
  ];
  users.mark = {
    classes = [ "homeManager" ];
    includes = markHome ++ [
      den.aspects.zsh-account
      den.aspects.desktop
      { homeManager.feltnerm.theme = lib.mkForce "catppuccin-mocha"; }
    ];
  };
}
