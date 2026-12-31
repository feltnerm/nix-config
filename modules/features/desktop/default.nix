{
  # Select the OS and Home Manager classes independently at host and user scope.
  den.aspects.desktop = {
    nixos =
      _:
      {
        services.greetd.enable = true;
        services.pipewire.enable = true;
        programs.hyprland.enable = true;
      };
    homeManager.imports = [ ../../home-manager/desktop/enable.nix ];
  };

  # Preserve the native-option guards even on hosts that don't select desktop.
  den.default.nixos.imports = [
    ../../nixos/gui/defaults.nix
    ../../nixos/gui/fonts.nix
  ];
}
