{
  # Keep the same plain module entry point for downstream flakes.
  imports = [
    ../features/darwin/defaults.nix
    ../features/darwin/homebrew.nix
    ../features/darwin/window-management.nix
  ];
}
