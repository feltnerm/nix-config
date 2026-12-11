{
  imports = [
    ./den
    ./den/inventory.nix

    ./darwin.nix
    ./devshells.nix
    ./home.nix
    ./overlays.nix
    ./nixos.nix
    ./pkgs.nix
    ./topology.nix
    ./treefmt.nix
    ../tests/den/checks.nix
  ];
}
