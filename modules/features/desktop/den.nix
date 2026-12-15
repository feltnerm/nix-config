{
  # Select the OS and Home Manager classes independently at host and user scope.
  den.aspects.desktop = {
    nixos.imports = [ ./nixos.nix ];
    homeManager.imports = [ ./home-manager.nix ];
  };

  # Preserve the native-option guards even on hosts that don't select desktop.
  den.default.nixos.imports = [
    ./nixos-defaults.nix
    ./nixos-fonts.nix
  ];
}
