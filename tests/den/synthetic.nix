{
  den,
  inputs,
  lib,
  ...
}:
let
  minimalHome = {
    home.stateVersion = "25.05";
    stylix.enable = false;
  };
  desktopUser = {
    loadConfig = false;
    loadHomeConfig = false;
    loadSharedHomeConfig = false;
    classes = [ "homeManager" ];
    includes = [ { homeManager = minimalHome; } ];
  };
in
{
  feltnerm.conventions = {
    configsPath = ./configs;
    userConfigsDirName = "accounts";
    userHomeConfigsDirName = "profiles";
    homeConfigsDirName = "shared";
  };

  den.hosts.x86_64-linux.smoke = {
    includes = [
      {
        nixos = {
          imports = [ inputs.disko.nixosModules.disko ];
          options.denSmoke = lib.mkOption { type = lib.types.str; };
          config.denSmoke = "inline-host";
        };
      }
    ];
    users.testuser = {
      classes = [ "homeManager" ];
      includes = [ { user.description = "inline-user"; } ];
    };
    users.desktopuser = desktopUser // {
      includes = desktopUser.includes ++ [ den.aspects.desktop ];
    };
    users.account = {
      classes = [ "user" ];
      loadConfig = false;
      includes = [
        den.aspects.zsh-account
        { nixos.environment.variables.DEN_UNACCEPTED_USER = "not forwarded"; }
      ];
    };
    users.account-with-shell-override = {
      classes = [ "user" ];
      loadConfig = false;
      includes = [
        den.aspects.zsh-account
        { user.shell = "/bin/sh"; }
      ];
    };
  };

  den.hosts.x86_64-linux.desktop-host-only = {
    loadConfig = false;
    includes = [
      den.aspects.desktop
      { nixos.system.stateVersion = "25.11"; }
    ];
    users.desktopuser = desktopUser;
  };

  den.homes.x86_64-linux = {
    inline = {
      userName = "testuser";
      loadConfig = false;
      includes = [ { homeManager = minimalHome; } ];
    };
    shell-only = {
      userName = "testuser";
      loadConfig = false;
      includes = [
        den.aspects.home-shell
        { homeManager = minimalHome; }
      ];
    };
    developer-only = {
      userName = "testuser";
      loadConfig = false;
      includes = [
        den.aspects.home-developer
        { homeManager = minimalHome; }
      ];
    };
    profile-tools-only = {
      userName = "testuser";
      loadConfig = false;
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
      loadConfig = false;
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
    "testuser@smoke".includes = [
      {
        homeManager = { osConfig, ... }: {
          home.sessionVariables = {
            DEN_OS = osConfig.networking.hostName;
            DEN_HOME = "inline-home";
          };
        };
      }
    ];
  };

  den.hosts.aarch64-darwin.smoke-mac = {
    loadConfig = false;
    users.macuser = {
      loadConfig = false;
      loadHomeConfig = false;
      loadSharedHomeConfig = false;
      classes = [ "homeManager" ];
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
