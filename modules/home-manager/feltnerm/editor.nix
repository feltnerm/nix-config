{ config, lib, ... }:
{
  programs.nixvim.enable = lib.mkIf config.feltnerm.enable (lib.mkDefault true);
}
