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
  system.stateVersion = "25.11";
}
