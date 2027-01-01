# Integration host fixture. Exercises convention discovery, per-layer module
# loading, account renaming, and the acceptance boundary.
{
  den,
  inputs,
  lib,
  ...
}:
{
  system = "x86_64-linux";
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
    home = { };
    includes = [ { user.description = "inline-user"; } ];
  };
  users.desktopuser = {
    classes = [ "homeManager" ];
    acceptHostContent = false;
    home = {
      profile = null;
    };
    includes = [
      den.aspects.desktop
      {
        homeManager = {
          home.stateVersion = "25.05";
          stylix.enable = false;
        };
      }
    ];
  };
  users.account = {
    acceptHostContent = false;
    includes = [
      den.aspects.zsh-account
      { nixos.environment.variables.DEN_UNACCEPTED_USER = "not forwarded"; }
    ];
  };
  users.account-with-shell-override = {
    acceptHostContent = false;
    includes = [
      den.aspects.zsh-account
      { user.shell = "/bin/sh"; }
    ];
  };
  # Convention paths key off the directory id (`renamed`), while the OS account
  # uses the overridden login name.
  users.renamed = {
    userName = "renamed-login";
    acceptHostContent = false;
    includes = [ { user.description = "renamed-account"; } ];
  };
}
