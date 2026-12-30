{
  # Native NixOS bundle. Importing this applies baseline policy and the
  # native-option guarded defaults only; opt-in features (desktop, kanata,
  # laptop, bluetooth, vm-base) are activated through Den aspects or their
  # named `nixosModules.*` exports.
  imports = [
    ./base.nix
    ./security.nix
    ./openssh.nix
    ./gui
  ];
}
