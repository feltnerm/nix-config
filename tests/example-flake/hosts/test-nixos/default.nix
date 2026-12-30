{ pkgs, lib, ... }:
{
  # Minimal base system to ensure the config evaluates
  boot.isContainer = true;
  system.stateVersion = "24.05";

  # Require a package provided by the downstream overlay.
  environment.systemPackages = [ pkgs.chuckscii ];

  # Very basic network settings
  networking.hostName = lib.mkDefault "test-minimal";

  # Avoid building man cache in CI to stabilize builds
  documentation.man.cache.enable = false;
}
