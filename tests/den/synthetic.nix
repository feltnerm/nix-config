{
  den,
  inputs,
  ...
}:
let
  minimalHome = {
    home.stateVersion = "25.05";
    stylix.enable = false;
  };
in
{
  feltnerm.conventions.configsPath = ./configs;

  # Standalone homes declared inline. The `testuser` shared profile lives under
  # configs/home/testuser and is reused by the smoke host's integrated home, but
  # publishes no standalone output.
  den.homes.x86_64-linux = {
    inline = {
      userName = "testuser";
      includes = [ { homeManager = minimalHome; } ];
    };
    shell-only = {
      userName = "testuser";
      includes = [
        den.aspects.home-shell
        { homeManager = minimalHome; }
      ];
    };
    developer-only = {
      userName = "testuser";
      includes = [
        den.aspects.home-developer
        { homeManager = minimalHome; }
      ];
    };
    profile-tools-only = {
      userName = "testuser";
      includes = [
        den.aspects.home-git-tools
        den.aspects.home-gpg
        den.aspects.home-editorconfig
        {
          homeManager = minimalHome // {
            programs.gh.enable = false;
            programs.ssh.enable = false;
          };
        }
      ];
    };
    yubikey-fido-only = {
      userName = "testuser";
      includes = [
        den.aspects.home-yubikey
        {
          homeManager = minimalHome // {
            feltnerm.yubikey.enablePiv = false;
            feltnerm.theme = "gruvbox-dark-hard";
            services.gpg-agent.enable = true;
          };
        }
      ];
    };
    ai-only = {
      userName = "testuser";
      includes = [
        den.aspects.home-ai
        den.aspects.home-editor
        { homeManager = minimalHome; }
      ];
    };
    gpg-only = {
      userName = "testuser";
      includes = [
        den.aspects.home-shell
        den.aspects.home-gpg
        { homeManager = minimalHome; }
      ];
    };
    "testuser@smoke".includes = [
      # A host-bound standalone home still layers the shared profile module.
      { homeManager.imports = [ ./configs/home/testuser/default.nix ]; }
      {
        homeManager =
          { osConfig, ... }:
          {
            home.sessionVariables = {
              DEN_OS = osConfig.networking.hostName;
              DEN_HOME = "inline-home";
            };
          };
      }
    ];
  };

  den.hosts.aarch64-darwin.smoke-mac = {
    users.macuser = {
      classes = [ "homeManager" ];
      acceptHostContent = false;
      includes = [ { homeManager = minimalHome; } ];
    };
    includes = [
      # A real darwin host imports the public darwin module; there is no
      # darwin aspect in the production flake, so the fixture does the same.
      { darwin.imports = [ ../../modules/darwin/default.nix ]; }
      { darwin.imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ]; }
      {
        darwin.system = {
          stateVersion = 6;
          primaryUser = "macuser";
        };
      }
    ];
  };
}
