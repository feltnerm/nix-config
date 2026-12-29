{
  description = "feltnerm";

  nixConfig = {
    commit-lockfile-summary = "chore(flake.lock): update inputs";
  };

  inputs = {

    /**
      Package inputs
    */

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Optional alternate channels (currently unused):
    # nixpkgs-master.url = "github:nixos/nixpkgs/master";  # useful for testing latest changes
    # nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-24.05";  # pin older stable release

    darwin = {
      url = "github:lnl7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    hardware.url = "github:nixos/nixos-hardware";
    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # agenix.url = "github:ryantm/agenix";
    agenix.url = "github:yaxitech/ragenix";

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
    };

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    /**
      DevOps stuff
    */

    /**
      flake stuff
    */

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    den.url = "github:denful/den/77802391d488bf01bf36b1710ac7f62fc180e476";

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
