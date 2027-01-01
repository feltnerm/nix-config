# Keep nix-shell on the same locked dev shell as nix develop.
{
  system ? builtins.currentSystem,
}:
(builtins.getFlake (toString ./.)).devShells.${system}.default
