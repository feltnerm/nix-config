{ feltnerm, ... }:
{
  # Running models locally is independent of AI-assisted developer tooling.
  feltnerm.local-ai.homeManager.imports = [ ../../home-manager/ai/default.nix ];
  # Keep the old name available to consumers of the exported namespace.
  feltnerm.ai.includes = [ feltnerm.local-ai ];
}
