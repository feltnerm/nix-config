{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.feltnerm) theme;
  builders = {
    nixos = inputs.nixpkgs.lib.nixosSystem;
    darwin = inputs.darwin.lib.darwinSystem;
  };
  homeDirectory =
    system: username:
    if lib.hasSuffix "-darwin" system then "/Users/${username}" else "/home/${username}";
  supported = host: host != null && builtins.hasAttr (host.class or "external") builders;
in
{
  den.default = {
    nixos = {
      imports = [
        ./system.nix
        ../../modules/nixos
        inputs.stylix.nixosModules.stylix
        inputs.agenix.nixosModules.default
        inputs.nix-topology.nixosModules.default
      ];
      # Den hosts select aspects. The plain module export keeps the legacy options.
      disabledModules = [
        ../../modules/nixos/kanata.nix
        ../../modules/nixos/laptop.nix
        ../../modules/nixos/bluetooth.nix
        ../../modules/nixos/gui
        # The fleet uses native networking options, not this downstream opt-in.
        ../../modules/nixos/networking.nix
        # Den applies these defaults separately; keep the aggregate for consumers.
        ../../modules/nixos/security.nix
        ../../modules/nixos/services
      ];
    };
    darwin.imports = [
      ./system.nix
      inputs.stylix.darwinModules.stylix
      inputs.agenix.darwinModules.default
    ];
    homeManager = {
      imports = [ ../../modules/home-manager ];
      disabledModules = [
        ../../modules/home-manager/gui.nix
        ../../modules/home-manager/feltnerm/shell-tools.nix
        ../../modules/home-manager/feltnerm/developer.nix
        ../../modules/home-manager/feltnerm/editor.nix
        ../../modules/home-manager/stylix.nix
        ../../modules/home-manager/yubikey.nix
      ];
      nixpkgs.config.allowUnfree = true;
    };
  };

  # Some unchanged config files use `inputs` to determine `imports`, so ordinary
  # _module.args is too late. Den still supplies the modules and owns the outputs.
  den.schema.host.imports = [
    (
      { host, ... }:
      lib.mkIf (supported host) {
        instantiate = lib.mkDefault (
          args:
          builders.${host.class} (
            args
            // {
              specialArgs = {
                inherit inputs;
                hostname = host.name;
              };
            }
          )
        );
      }
    )
  ];

  den.schema.host.includes = [
    (
      {
        host,
        user ? null,
        home ? null,
      }:
      lib.optionalAttrs (user == null && home == null && supported host) {
        ${host.class} = { options, ... }: {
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
            # Only set these options when Den has imported the HM integration.
            (lib.optionalAttrs (options ? home-manager) {
              home-manager = {
                useGlobalPkgs = false;
                useUserPackages = true;
                backupFileExtension = "bak";
                extraSpecialArgs = {
                  inherit inputs;
                  inherit (host) system;
                  hostname = host.name;
                  feltnermTheme = theme;
                };
              };
            })
          ];
        };
      }
    )
  ];

  den.schema.user.includes = [
    (
      {
        host,
        user,
        home ? null,
      }:
      lib.optionalAttrs (home == null && supported host) (
        let
          username = user.userName;
          directory = homeDirectory host.system username;
        in
        lib.optionalAttrs (builtins.elem "homeManager" user.classes) {
          homeManager.home = {
            inherit username;
            homeDirectory = lib.mkDefault directory;
          };
        }
      )
    )
  ];

  den.schema.home.imports = [
    (
      { home, ... }:
      lib.mkIf (home.class == "homeManager") {
        instantiate = lib.mkDefault (
          { pkgs, modules }:
          inputs.home-manager.lib.homeManagerConfiguration {
            inherit pkgs modules;
            extraSpecialArgs = {
              inherit inputs;
              username = home.userName;
              feltnermTheme = theme;
            }
            // lib.optionalAttrs (home.host != null && home.host ? intoAttr) {
              # Preserve Den's osConfig for a standalone home bound to a known host.
              osConfig = lib.attrByPath (home.host.intoAttr ++ [ "config" ]) null config.flake;
            };
          }
        );
      }
    )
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
