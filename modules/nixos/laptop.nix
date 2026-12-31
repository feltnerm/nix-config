{ lib, pkgs, ... }:
{
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = lib.mkDefault "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = lib.mkDefault "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = lib.mkDefault "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = lib.mkDefault "power";
    };
  };

  services.thermald.enable = true;

  # Power tools used by the laptop power stack. Plain list so these merge with
  # the shared and host package lists; a whole-list `mkDefault` would let a
  # higher-priority definition discard them. `blueman` is provided by
  # `services.blueman.enable` and is not repeated here.
  environment.systemPackages = with pkgs; [
    brightnessctl
    powertop
  ];
}
