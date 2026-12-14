{
  config,
  den,
  lib,
  ...
}:
let
  inherit (config.feltnerm) conventions;
  root = conventions.configsPath;

  load =
    label: preferred: fallback:
    if builtins.pathExists preferred then
      preferred
    else if builtins.pathExists fallback then
      fallback
    else
      throw "feltnerm: no conventional ${label} config found; tried ${toString preferred} and ${toString fallback}";

  hostDir = host: root + "/${host.class}/${host.name}";
  hostFile =
    host:
    load "host '${host.name}' (${host.class})" (hostDir host + "/default.nix") (
      hostDir host + "/${host.name}.nix"
    );
  userFile =
    layer: dir: host: user:
    let
      base = hostDir host + "/${dir}/${user.userName}";
    in
    load "${layer} '${user.userName}@${host.name}' (${host.class})" (base + "/default.nix") (
      base + ".nix"
    );
  sharedHomeFile =
    username:
    let
      base = root + "/${conventions.homeConfigsDirName}/${username}";
    in
    load "shared home '${username}'" (base + "/default.nix") (base + "/${username}.nix");

  supported =
    host:
    host != null
    && builtins.elem (host.class or null) [
      "nixos"
      "darwin"
    ];
  layerOption =
    label: lib.mkEnableOption "loading the conventional ${label} module" // { default = true; };
in
{
  den.schema.host.options.loadConfig = layerOption "host";
  den.schema.user.options = {
    loadConfig = layerOption "OS user";
    loadHomeConfig = layerOption "host-specific home";
    loadSharedHomeConfig = layerOption "shared home";
  };
  den.schema.home.options.loadConfig = layerOption "shared home";

  den.schema.host.includes = [
    (
      {
        host,
        user ? null,
        home ? null,
      }:
      lib.optionalAttrs (user == null && home == null && supported host) (
        let
          # Legacy user files are complete OS modules, not `user` fragments.
          users = builtins.attrNames (lib.filterAttrs (_: account: account.loadConfig) host.users);
        in
        {
          includes = lib.optional (users != [ ]) (den.batteries.user-aspects { inherit users; });
          ${host.class}.imports = lib.optional host.loadConfig (hostFile host);
        }
      )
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
        lib.optionalAttrs user.loadConfig {
          ${host.class}.imports = [ (userFile "OS user" conventions.userConfigsDirName host user) ];
        }
        // lib.optionalAttrs (builtins.elem "homeManager" user.classes) {
          homeManager.imports =
            lib.optional user.loadSharedHomeConfig (sharedHomeFile user.userName)
            ++ lib.optional user.loadHomeConfig (
              userFile "host home" conventions.userHomeConfigsDirName host user
            );
        }
      )
    )
  ];

  den.schema.home.includes = [
    (
      { home }:
      lib.optionalAttrs (home.class == "homeManager" && home.loadConfig) {
        homeManager.imports = [ (sharedHomeFile home.userName) ];
      }
    )
  ];
}
