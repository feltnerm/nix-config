{ inputs, ... }:
{
  imports = [
    inputs.den.flakeModule
    ./settings.nix
    ./compatibility.nix
    ./conventions.nix
    ./kanata.nix
    ./laptop.nix
    ./bluetooth.nix
    ./security.nix
    ./desktop.nix
    ./darwin.nix
    ./home-shell.nix
    ./home-profile.nix
    ./home-developer.nix
    ./home-theme.nix
    ./home-yubikey.nix
  ];

  # Den also supplies flake-parts' `systems`. Define the list here only.
  den.systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];

  # Require explicit host acceptance of user-scope OS modules.
  den.migrations.user-host-content.acknowledged = true;
}
