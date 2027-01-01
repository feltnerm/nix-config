{
  # Native NixOS bundle. Importing this applies baseline policy and the
  # native-option guarded defaults only; features such as desktop, Kanata,
  # laptop power, Bluetooth, and QEMU guest support remain opt-in.
  imports = [
    ./base.nix
    ./security.nix
    ./openssh.nix
    ./gui
  ];
}
