{
  den,
  feltnerm,
  inputs,
  ...
}:
let
  minimalHome = {
    home.stateVersion = "25.05";
    stylix.enable = false;
  };
  gruvbox = "${inputs.nixpkgs.legacyPackages.x86_64-linux.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
in
{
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
        den.aspects.shell.default
        { homeManager = minimalHome; }
      ];
    };
    shell-full-only = {
      userName = "testuser";
      includes = [
        den.aspects.shell.full
        { homeManager = minimalHome; }
      ];
    };
    developer-only = {
      userName = "testuser";
      includes = [
        den.aspects.developer
        { homeManager = minimalHome; }
      ];
    };
    profile-tools-only = {
      userName = "testuser";
      includes = [
        den.aspects.git-tools
        den.aspects.gpg
        den.aspects.editorconfig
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
        den.aspects.yubikey.fido
        {
          homeManager = minimalHome // {
            stylix.base16Scheme = gruvbox;
            services.gpg-agent.enable = true;
          };
        }
      ];
    };
    yubikey-piv-disabled = {
      userName = "testuser";
      includes = [
        den.aspects.yubikey
        {
          homeManager = minimalHome // {
            services.yubikey-agent.enable = false;
            services.gpg-agent.enable = true;
          };
        }
      ];
    };
    editor-only = {
      userName = "testuser";
      includes = [
        den.aspects.editor
        { homeManager = minimalHome; }
      ];
    };
    ai-addon-only = {
      userName = "testuser";
      includes = [
        den.aspects.developer.ai
        { homeManager = minimalHome; }
      ];
    };
    developer-with-ai = {
      userName = "testuser";
      includes = [
        den.aspects.developer
        den.aspects.developer.ai
        { homeManager = minimalHome; }
      ];
    };
    local-ai = {
      userName = "testuser";
      includes = [
        feltnerm.local-ai
        { homeManager = minimalHome; }
      ];
    };
    local-ai-legacy = {
      userName = "testuser";
      includes = [
        feltnerm.ai
        { homeManager = minimalHome; }
      ];
    };
    gpg-only = {
      userName = "testuser";
      includes = [
        den.aspects.shell.full
        den.aspects.gpg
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
      {
        darwin.system = {
          stateVersion = 6;
          primaryUser = "macuser";
        };
      }
    ];
  };
}
