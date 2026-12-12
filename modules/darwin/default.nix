{
  # Keep the same plain module entry point for downstream flakes.
  imports = [
    ./defaults.nix
    ./homebrew.nix
    ./window-management.nix
  ];
}
