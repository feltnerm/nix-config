{
  imports = [
    ../features/desktop/nixos-option.nix
    ../features/security/nixos-openssh.nix

    ../features/security/nixos-security.nix
    ./networking.nix

    ../features/kanata/nixos-option.nix
    ../features/laptop/nixos-option.nix
    ../features/bluetooth/nixos-option.nix

    ./base.nix
  ];
}
