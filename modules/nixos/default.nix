{
  imports = [
    ../features/desktop/nixos-option.nix
    ./services

    ./security.nix
    ./networking.nix

    ./kanata.nix
    ./laptop.nix
    ./bluetooth.nix

    ./base.nix
  ];
}
