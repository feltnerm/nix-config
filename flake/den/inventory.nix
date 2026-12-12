{ den, lib, ... }:
{
  den.hosts.x86_64-linux = {
    codemonkey = {
      includes = [
        den.aspects.kanata
        den.aspects.desktop
      ];
      users.mark = {
        classes = [ "homeManager" ];
        includes = [
          den.aspects.desktop
          den.aspects.home-shell
          { homeManager.feltnerm.theme = lib.mkForce "catppuccin-mocha"; }
        ];
      };
    };
    markbook = {
      includes = [
        den.aspects.kanata
        den.aspects.laptop
        den.aspects.bluetooth
        den.aspects.desktop
      ];
      users.mark = {
        classes = [ "homeManager" ];
        includes = [
          den.aspects.desktop
          den.aspects.home-shell
          { homeManager.feltnerm.theme = lib.mkForce "catppuccin-latte"; }
        ];
      };
    };
    virtmark.includes = [ den.aspects.vm-base ];
  };

  den.aspects.vm-base.nixos.imports = [ ../../modules/nixos/vm-base.nix ];

  # Same name on two systems: Den publishes homeConfigurations."mark@<system>".
  den.homes.x86_64-linux.mark.includes = [ den.aspects.home-shell ];
  den.homes.aarch64-darwin.mark.includes = [ den.aspects.home-shell ];
}
