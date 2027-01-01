{
  ...
}:
{
  # One-line aspects that only wire a native module to the NixOS class. Kept
  # here instead of in per-feature wrapper files.
  den.aspects.kanata.nixos.imports = [ ../nixos/kanata.nix ];
  den.aspects.laptop.power.nixos.imports = [ ../nixos/laptop.nix ];
  den.aspects.bluetooth.nixos.imports = [ ../nixos/bluetooth.nix ];
  den.aspects.vm.qemu.nixos.imports = [ ../nixos/vm-base.nix ];

  # Den feature registry. Importing this directory registers every feature
  # aspect. Order matches the historical flat registration in
  # flake/den/default.nix so package-list merge order is preserved.
  imports = [
    ./feltnerm
    ./desktop
    ./shell
    ./git-tools
    ./gpg
    ./editorconfig
    ./developer
    ./editor
    ./theme
    ./yubikey
  ];
}
