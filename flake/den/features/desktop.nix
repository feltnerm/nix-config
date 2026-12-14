{
  # Select the OS and Home Manager classes independently at host and user scope.
  den.aspects.desktop = {
    nixos.imports = [ ../../../modules/nixos/gui/desktop.nix ];
    homeManager.imports = [ ../../../modules/home-manager/gui/desktop.nix ];
  };

  # Preserve the native-option guards even on hosts that don't select desktop.
  den.default.nixos.imports = [
    ../../../modules/nixos/gui/defaults.nix
    ../../../modules/nixos/gui/fonts.nix
  ];
}
