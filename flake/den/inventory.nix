# Explicit host/home registry. This file answers what exists; each host's
# selection (which bundles it runs and which accounts it manages) lives next to
# its config under configs/. `virtmark` is a small test host and stays inline.
{
  den,
  inputs,
  lib,
  ...
}:
let
  markHome = import ../../configs/home/mark/selection.nix { inherit den; };
in
{
  den.hosts.x86_64-linux = {
    codemonkey = import ../../configs/nixos/codemonkey/selection.nix {
      inherit den inputs lib;
    };
    markbook = import ../../configs/nixos/markbook/selection.nix {
      inherit den inputs lib;
    };
    virtmark.includes = [ den.aspects.vm-base ];
  };

  # Same name on two systems: Den publishes homeConfigurations."mark@<system>".
  den.homes.x86_64-linux.mark.includes = markHome;
  den.homes.aarch64-darwin.mark.includes = markHome;
}
