{
  # Select the system services and Home Manager profile independently.
  den.aspects.desktop = {
    system.nixos = {
      services.greetd.enable = true;
      services.pipewire.enable = true;
      programs.hyprland.enable = true;
    };
    profile.homeManager.imports = [ ../../home-manager/desktop/enable.nix ];
  };
}
