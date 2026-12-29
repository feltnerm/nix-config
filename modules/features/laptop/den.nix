{
  den.aspects.laptop.nixos =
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

      # Keep this fallback at its original priority; it does not add packages when
      # the host already defines environment.systemPackages.
      environment.systemPackages = lib.mkDefault (
        with pkgs;
        [
          blueman
          brightnessctl
          powertop
        ]
      );
    };
}
