/**
  nixos
*/
_: {
  imports = [ ];

  flake.nixosModules = {
    default = ../modules/nixos;
    vm-base = ../modules/nixos/vm-base.nix;
    wsl-base = ../modules/nixos/wsl-base.nix;
  };

}
