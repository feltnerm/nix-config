# Hostname and account defaults (native OS definitions, kept at `mkDefault` so
# host configs can override them), plus Home Manager integration and standalone
# home identity wiring.
{
  inputs,
  lib,
  ...
}:
let
  homeDirectory =
    system: username:
    if lib.hasSuffix "-darwin" system then "/Users/${username}" else "/home/${username}";
  supportedHost =
    host:
    host != null
    && builtins.elem (host.class or null) [
      "nixos"
      "darwin"
    ];
in
{
  den.schema.host.includes = [
    (
      {
        host,
        user ? null,
        home ? null,
      }:
      lib.optionalAttrs (user == null && home == null && supportedHost host) {
        ${host.class} = {
          config = lib.mkMerge [
            {
              networking.hostName = lib.mkDefault host.hostName;
              nixpkgs.config.allowUnfree = true;
              # Account defaults are native OS definitions: routing the defaults
              # through Den's user class would collapse their override priority.
              users.users = lib.listToAttrs (
                lib.mapAttrsToList (
                  _: account:
                  let
                    username = account.userName;
                  in
                  lib.nameValuePair username (
                    {
                      name = lib.mkDefault username;
                      home = lib.mkDefault (homeDirectory host.system username);
                    }
                    // lib.optionalAttrs (host.class == "nixos") {
                      isNormalUser = lib.mkDefault true;
                      createHome = lib.mkDefault true;
                      extraGroups = [ username ];
                    }
                  )
                ) host.users
              );
            }
            (lib.optionalAttrs (host.class == "nixos") {
              users.groups = lib.listToAttrs (
                lib.mapAttrsToList (_: account: lib.nameValuePair account.userName { }) host.users
              );
            })
          ];
        };
      }
    )
  ];

  # Home Manager integration settings belong on the host, so give them to every
  # host that enables the homeManager class. The `os` class forwards them to the
  # host's own NixOS/darwin configuration.
  den.schema.hm-host.includes = [
    {
      os =
        { host, ... }:
        {
          home-manager = {
            useGlobalPkgs = false;
            useUserPackages = true;
            backupFileExtension = "bak";
            extraSpecialArgs = {
              inherit (host) system;
              hostname = host.name;
            };
          };
        };
    }
  ];

  den.schema.home.includes = [
    (
      { home }:
      lib.optionalAttrs (home.class == "homeManager") {
        homeManager = {
          imports = [ inputs.agenix.homeManagerModules.default ];
          home = {
            username = home.userName;
            homeDirectory = lib.mkDefault (homeDirectory home.system home.userName);
          };
        };
      }
    )
  ];
}
