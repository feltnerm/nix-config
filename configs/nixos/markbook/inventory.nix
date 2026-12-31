# markbook host declaration. Native settings live in ./default.nix; hardware,
# disks, and account overrides stay in their own files.
{
  den,
  inputs,
  lib,
  ...
}:
{
  system = "x86_64-linux";
  includes = [
    { nixos.imports = [ inputs.hardware.nixosModules.apple-macbook-pro-11-1 ]; }
    # `hardware.facetimehd.enable` (see hardware.nix) pulls unfree firmware.
    (den.batteries.unfree [ "facetimehd-firmware" ])
    den.aspects.kanata
    den.aspects.laptop
    den.aspects.bluetooth
    den.aspects.desktop
  ];
  users.mark = {
    home = { };
    includes = [
      den.aspects.zsh-account
      den.aspects.desktop
      { homeManager.feltnerm.theme = lib.mkForce "catppuccin-latte"; }
    ];
  };
}
