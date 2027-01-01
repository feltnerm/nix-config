/**
  home-manager
*/
{ inputs, ... }:
let
  modules = {
    default = ../../modules/home-manager;
    profile = ../../modules/home-manager/profile.nix;
    desktop = ../../modules/home-manager/desktop/enable.nix;
    developer = ../../modules/home-manager/developer/default.nix;
    developer-ai = ../../modules/home-manager/developer/ai/default.nix;
    ai = ../../modules/home-manager/ai/default.nix;
    yubikey = ../../modules/home-manager/yubikey/default.nix;
    yubikey-fido = ../../modules/home-manager/yubikey/fido.nix;
    yubikey-piv = ../../modules/home-manager/yubikey/piv.nix;
  };
in
{
  imports = [
    inputs.home-manager.flakeModules.default
  ];

  flake.homeModules = modules;

  # Preferred name; `homeModules` is kept as an alias for existing consumers.
  flake.homeManagerModules = modules;
}
