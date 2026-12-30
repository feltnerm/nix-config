{
  # Shared by the production flake and synthetic checks. The production
  # inventory is imported separately by flake/default.nix.
  # Keep the core wiring and feature registrations at the same import depth.
  # Nesting the feature imports changes the merge order of shared package
  # lists, so splice the feature registry's import list instead of importing
  # the registry module itself.
  imports = [
    ./core/framework.nix
    ./core/settings.nix
    ./core/compatibility.nix
    ./core/conventions.nix
  ]
  ++ (import ../../modules/features).imports;
}
