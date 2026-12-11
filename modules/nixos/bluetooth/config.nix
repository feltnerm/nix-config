{ lib, ... }:
{
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = lib.mkDefault true;
  services.blueman.enable = true;
}
