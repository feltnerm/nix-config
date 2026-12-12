{ den, inputs, ... }:
{
  den.aspects.darwin-defaults.darwin.imports = [ ../../../modules/darwin/defaults.nix ];
  den.aspects.darwin-homebrew.darwin.imports = [
    inputs.nix-homebrew.darwinModules.nix-homebrew
    ../../../modules/darwin/homebrew.nix
  ];
  den.aspects.darwin-window-management.darwin.imports = [
    ../../../modules/darwin/window-management.nix
  ];

  # Apply the same defaults to all Darwin hosts; native service toggles remain opt-in.
  den.default.includes = [
    den.aspects.darwin-defaults
    den.aspects.darwin-homebrew
    den.aspects.darwin-window-management
  ];
}
