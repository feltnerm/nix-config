{ hostname, inputs, ... }:
{
  imports =
    assert hostname == "smoke" && inputs ? nixpkgs;
    [
      ({ config, ... }: {
        environment.variables.DEN_HOST =
          assert config.denSmoke == "inline-host";
          "host-fallback";
      })
    ];
  networking.hostName = "override-hostname";
  # Device metadata alone must not select Kanata.
  services.kanata.keyboards.internalKeyboard.devices = [ "/dev/input/fixture" ];
  system.stateVersion = "25.11";
}
