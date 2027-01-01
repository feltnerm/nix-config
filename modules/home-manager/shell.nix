{
  # The full shell: the everyday setup in ./shell/default.nix plus the broader
  # toolkit in ./shell/extras.nix. Kept as one module for the public
  # `homeModules.profile` export; Den selects the same two pieces through the
  # `shell.default` and `shell.full` aspects.
  imports = [
    ./shell/default.nix
    ./shell/extras.nix
  ];
}
