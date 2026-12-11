{ den, lib, ... }:
{
  # Imported only by the isolated check until Den can load the real configs/ modules.
  den.hosts.x86_64-linux = {
    codemonkey.users.mark = {
      classes = [ "homeManager" ];
      includes = [ { homeManager.feltnerm.theme = lib.mkForce "catppuccin-mocha"; } ];
    };
    markbook.users.mark = {
      classes = [ "homeManager" ];
      includes = [ { homeManager.feltnerm.theme = lib.mkForce "catppuccin-latte"; } ];
    };
    virtmark.includes = [ den.aspects.vm-base ];
  };

  den.aspects.vm-base.nixos.imports = [ ../../modules/nixos/vm-base.nix ];

  den.homes.x86_64-linux.mark = { };
  den.homes.aarch64-darwin.mark = { };
}
