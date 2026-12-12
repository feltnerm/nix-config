{
  den,
  inputs,
  lib,
  ...
}:
let
  markHome = [
    den.aspects.home-shell
    den.aspects.home-git-tools
    den.aspects.home-gpg
    den.aspects.home-editorconfig
    den.aspects.home-developer
    den.aspects.home-ai
    den.aspects.home-editor
    den.aspects.home-yubikey
  ];
in
{
  den.hosts.x86_64-linux = {
    codemonkey = {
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
    };
    markbook = {
      includes = [
        { nixos.imports = [ inputs.hardware.nixosModules.apple-macbook-pro-11-1 ]; }
        den.aspects.kanata
        den.aspects.laptop
        den.aspects.bluetooth
        den.aspects.desktop
      ];
      users.mark = {
        classes = [ "homeManager" ];
        includes = markHome ++ [
          den.aspects.zsh-account
          den.aspects.desktop
          { homeManager.feltnerm.theme = lib.mkForce "catppuccin-latte"; }
        ];
      };
    };
    virtmark.includes = [ den.aspects.vm-base ];
  };

  # Same name on two systems: Den publishes homeConfigurations."mark@<system>".
  den.homes.x86_64-linux.mark.includes = markHome;
  den.homes.aarch64-darwin.mark.includes = markHome;
}
