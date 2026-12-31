# Deliberately invalid: a discovered host with no `default.nix` and no
# `module = null` override. Discovery must reject it.
{
  system = "x86_64-linux";
}
