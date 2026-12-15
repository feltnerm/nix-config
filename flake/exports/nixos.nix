/**
  nixos
*/
_: {
  imports = [ ];

  flake.nixosModules = {
    default = ../../modules/nixos;
    vm-base = ../../modules/features/vm-base/nixos.nix;
  };

}
