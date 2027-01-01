{ hostname, system, ... }:
{
  home.sessionVariables.DEN_HOST_HOME =
    assert hostname == "smoke" && system == "x86_64-linux";
    "host-home-fallback";
}
