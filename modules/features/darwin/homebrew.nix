{ config, lib, ... }:
{
  nix-homebrew = lib.mkIf config.homebrew.enable {
    enable = true;
  };

  homebrew = lib.mkIf config.homebrew.enable {
    onActivation = {
      # enable homebrew auto-update during nix-darwin activation
      autoUpdate = lib.mkDefault false;
      cleanup = lib.mkDefault "none"; # uninstall?
      # enable homebrew to upgrade formulae during nix-darwin activation
      upgrade = lib.mkDefault true;
    };
    global = {
      # only update after nix-darwin activation, after _we_ run `brew update`
      autoUpdate = lib.mkDefault false;
    };

    taps = [ ];

    brews = [ ];

    casks = [
      # fonts
      #"font-hack"
      #"font-iosevka"
    ];
    # masApps = [];
  };

}
