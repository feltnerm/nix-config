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
  # Acceptance boundary: `true` forwards the account's user-scoped OS content
  # to the host; an omitted field does not.
  users.accepted = {
    acceptHostContent = true;
    includes = [ { nixos.environment.variables.DEN_ACCEPTED_USER = "accepted"; } ];
  };
  users.unaccepted = {
    includes = [ { nixos.environment.variables.DEN_UNACCEPTED_BY_DEFAULT = "unaccepted"; } ];
  };
  users.desktopuser = {
    # Even with host content accepted, the desktop profile must not enable OS services.
    acceptHostContent = true;
    home = {
      profile = null;
      includes = [
        den.aspects.desktop.profile
        {
          homeManager = {
            home.stateVersion = "25.05";
            stylix.enable = false;
          };
        }
      ];
    };
  };
  users.account = {
    acceptHostContent = false;
    includes = [
      den.aspects.shell.account
      { nixos.environment.variables.DEN_UNACCEPTED_USER = "not forwarded"; }
    ];
  };
  users.account-with-shell-override = {
    acceptHostContent = false;
    includes = [
      den.aspects.shell.account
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
