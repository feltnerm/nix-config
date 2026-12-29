{ lib, pkgs, ... }:
{
  services.greetd.enable = true;
  services.pipewire.enable = true;
  programs.hyprland.enable = true;

  environment.systemPackages = lib.mkDefault [
    pkgs.xdg-utils
    pkgs.kitty
  ];
}
