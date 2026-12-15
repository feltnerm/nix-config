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

    ../../modules/features/kanata/den.nix
    ../../modules/features/laptop/den.nix
    ../../modules/features/bluetooth/den.nix
    ../../modules/features/security/den.nix
    ../../modules/features/desktop/den.nix
    ../../modules/features/darwin/den.nix
    ../../modules/features/shell/den.nix
    ../../modules/features/git-tools/den.nix
    ../../modules/features/gpg/den.nix
    ../../modules/features/editorconfig/den.nix
    ../../modules/features/developer/den.nix
    ../../modules/features/editor/den.nix
    ../../modules/features/theme/den.nix
    ../../modules/features/yubikey/den.nix
    ../../modules/features/shell/accounts.nix
    ../../modules/features/vm-base/den.nix
  ];
}
