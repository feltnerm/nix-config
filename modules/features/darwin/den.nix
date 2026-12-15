{ den, inputs, ... }:
{
  den.aspects.darwin-defaults.darwin.imports = [ ./defaults.nix ];
  den.aspects.darwin-homebrew.darwin.imports = [
    inputs.nix-homebrew.darwinModules.nix-homebrew
    ./homebrew.nix
  ];
  den.aspects.darwin-window-management.darwin.imports = [
    ./window-management.nix
  ];

  # Apply the same defaults to all Darwin hosts; native service toggles remain opt-in.
  den.default.includes = [
    den.aspects.darwin-defaults
    den.aspects.darwin-homebrew
    den.aspects.darwin-window-management
  ];
}
