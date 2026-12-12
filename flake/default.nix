{
  imports = [
    ./den
    ./den/inventory.nix

    ./exports
    ./devshells.nix
    ./pkgs.nix
    ./topology.nix
    ./treefmt.nix
    ../tests/den/checks.nix
  ];
}
