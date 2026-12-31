{
  # Keep the same plain module entry point for downstream flakes.
  imports = [
    ./base.nix
    ./homebrew.nix
    ./window-management.nix
  ];
}
