{
  # Shared by the production flake and synthetic checks. The production
  # inventory is imported separately by flake/default.nix.
  # Keep the core wiring and feature registrations at the same import depth.
  # Nesting the core imports changes the merge order of shared package lists.
  imports = [
    ./core/framework.nix
    ./core/settings.nix
    ./core/compatibility.nix
    ./core/conventions.nix

    ./features/hardware/kanata.nix
    ./features/hardware/laptop.nix
    ./features/hardware/bluetooth.nix
    ./features/security.nix
    ../../modules/features/desktop/den.nix
    ./features/darwin.nix
    ./features/home/shell.nix
    ./features/home/profile.nix
    ./features/home/developer.nix
    ./features/home/theme.nix
    ./features/home/yubikey.nix
    ./features/accounts.nix
    ./features/vm.nix
  ];
}
