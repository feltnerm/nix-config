{
  lib,
  ...
}:
{
  imports = [
    ./feltnerm
    ./den

    ./darwin.nix
    ./devshells.nix
    ./flake-modules.nix
    ./home.nix
    ./overlays.nix
    ./nixos.nix
    ./pkgs.nix
    ./topology.nix
    ./treefmt.nix
    ../tests/den/flake-parts.nix
  ];

  feltnerm = {

    conventions = {
      configsPath = ../configs;
    };

    nixos = {
      hosts = {
        codemonkey = {
          users = {
            mark = {
              home = {
                modules = [ { feltnerm.theme = lib.mkForce "catppuccin-mocha"; } ];
              };
            };
          };
        };

        markbook = {
          users = {
            mark = {
              home = {
                modules = [ { feltnerm.theme = lib.mkForce "catppuccin-latte"; } ];
              };
            };
          };
        };
      };

      vms = {
        virtmark = { };
      };
    };

    home = {
      users = {
        mark = { };
      };
    };
  };
}
