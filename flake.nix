{
  description = "feltnerm";

  nixConfig = {
    commit-lockfile-summary = "chore(flake.lock): update inputs";
  };

  inputs = {
    # Platform and home builders
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    darwin = {
      url = "github:lnl7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # OS and home modules
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    hardware.url = "github:nixos/nixos-hardware";
    # Retained for the planned Facter integration; not imported yet.
    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";
    agenix.url = "github:yaxitech/ragenix";

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim.url = "github:nix-community/nixvim";

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Flake composition
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # Upgrade Den deliberately; scheduled lockfile updates won't move this revision.
    den.url = "github:denful/den/77802391d488bf01bf36b1710ac7f62fc180e476";

    # Packages and tooling
    nix-topology.url = "github:oddlama/nix-topology";
    pkgs-by-name-for-flake-parts.url = "github:drupol/pkgs-by-name-for-flake-parts";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs =
    {
      flake-parts,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ ./flake ];
    };
}
