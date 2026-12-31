# Shared by the production flake and synthetic checks. The production
# inventory is imported separately by flake/default.nix.
{ inputs, ... }:
{
  imports = [
    inputs.den.flakeModule
    ./options.nix
    ./identity.nix
    ../../modules/features
  ];

  # Reject undeclared inventory fields on hosts; other entity kinds stay open.
  den.schema.host.isStrict = true;

  # Den also supplies flake-parts' `systems`. Define the list here only.
  den.systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];

  # Require explicit host acceptance of user-scope OS modules. Den's transition
  # defaults otherwise leak user content into hosts; this adopts the end state
  # early. Drop once Den removes the flag (upstream denful/den#750).
  den.migrations.user-host-content.acknowledged = true;

  # Class modules every Den-built configuration gets.
  den.default = {
    nixos.imports = [
      ../../modules/shared
      ../../modules/nixos
      inputs.stylix.nixosModules.stylix
      inputs.agenix.nixosModules.default
      inputs.nix-topology.nixosModules.default
    ];
    darwin.imports = [
      ../../modules/shared
      ../../modules/darwin
      inputs.nix-homebrew.darwinModules.nix-homebrew
      inputs.stylix.darwinModules.stylix
      inputs.agenix.darwinModules.default
    ];
    homeManager = {
      imports = [ ../../modules/home-manager/base.nix ];
      nixpkgs.config.allowUnfree = true;
    };
  };
}
