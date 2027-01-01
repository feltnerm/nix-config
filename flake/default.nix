{
  imports = [
    ./den
    (import ./den/inventory.nix { configsPath = ../configs; })

    ./exports
    ./devshells.nix
    ./pkgs.nix
    ./topology.nix
    ./treefmt.nix
    ../tests/den/checks.nix
  ];
}
