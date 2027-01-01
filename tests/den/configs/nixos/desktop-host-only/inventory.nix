# Aspect-only host: no native module, all settings from `includes`.
{ den, ... }:
{
  system = "x86_64-linux";
  module = null;
  includes = [
    den.aspects.desktop.system
    { nixos.system.stateVersion = "25.11"; }
  ];
  users.desktopuser = {
    classes = [ "homeManager" ];
    acceptHostContent = false;
    home = {
      profile = null;
    };
    includes = [
      {
        homeManager = {
          home.stateVersion = "25.05";
          stylix.enable = false;
        };
      }
    ];
  };
}
