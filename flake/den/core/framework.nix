{ inputs, ... }:
{
  imports = [ inputs.den.flakeModule ];

  # Den also supplies flake-parts' `systems`. Define the list here only.
  den.systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];

  # Require explicit host acceptance of user-scope OS modules.
  den.migrations.user-host-content.acknowledged = true;
}
