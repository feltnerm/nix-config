# Filesystem inventory: discovers hosts and homes from the `configs/` tree.
#
# A host is declared by `configs/<class>/<id>/inventory.nix`; the directory name
# is the host id and the class. A shared home profile is declared by
# `configs/home/<id>/inventory.nix` (or its `default.nix`). The
# adapter validates the declarations and emits the native `den.hosts` /
# `den.homes` registries; `identity.nix` and the Den batteries do the rest. No
# module is imported by convention here: every path the inventory wants to load
# is resolved once, below, and attached to the entity's `includes`.
#
# `configsPath` is passed by the flake importing the adapter, so production and
# test fixtures can use different inventory roots without a flake option.
{ configsPath }:
{
  den,
  inputs,
  lib,
  ...
}:
let
  root = configsPath;
  profilesDirName = "home";

  # Canonical leaf directories under a host.
  userModuleDirName = "user";
  homeModuleDirName = "home";

  # --- filesystem helpers -------------------------------------------------
  readDir = path: if builtins.pathExists path then builtins.readDir path else { };
  dirEntries = path: builtins.attrNames (lib.filterAttrs (_: t: t == "directory") (readDir path));

  loadInventory =
    path:
    let
      value = import path;
    in
    if builtins.isFunction value then value { inherit den inputs lib; } else value;

  checkKeys =
    where: allowed: attrs:
    let
      bad = builtins.filter (key: !(builtins.elem key allowed)) (builtins.attrNames attrs);
    in
    if bad == [ ] then
      attrs
    else
      throw "feltnerm: ${where}: unknown field(s): ${lib.concatStringsSep ", " bad} (allowed: ${lib.concatStringsSep ", " allowed})";

  # One rule for every layer: an explicit `module` replaces the canonical path
  # (`null` skips the layer), a missing optional canonical file is fine, and a
  # missing required canonical file is an error.
  resolveModule =
    {
      label,
      entry,
      canonical,
      required,
    }:
    let
      hasOverride = entry ? module;
      override = entry.module or null;
      exists = path: path != null && builtins.pathExists path;
    in
    if hasOverride then
      if override == null then
        null
      else if exists override then
        override
      else
        throw "feltnerm: ${label}: module path does not exist: ${toString override}"
    else if exists canonical then
      canonical
    else if required then
      throw "feltnerm: ${label}: required module not found at ${toString canonical} (set module = null to skip)"
    else
      null;

  classOfSystem = system: if lib.hasSuffix "-darwin" system then "darwin" else "nixos";
  classChecked =
    class: system:
    !(builtins.elem class [
      "nixos"
      "darwin"
    ])
    || class == classOfSystem system;

  # --- shared home profiles -----------------------------------------------
  profilesDir = root + "/${profilesDirName}";
  profileFields = [
    "includes"
    "module"
    "standalone"
  ];
  standaloneFields = [
    "systems"
    "userName"
    "includes"
  ];

  profileIds = builtins.filter (
    id:
    builtins.pathExists (profilesDir + "/${id}/inventory.nix")
    || builtins.pathExists (profilesDir + "/${id}/default.nix")
  ) (dirEntries profilesDir);

  profiles = builtins.listToAttrs (
    map (
      id:
      let
        inventoryPath = profilesDir + "/${id}/inventory.nix";
        entry =
          if builtins.pathExists inventoryPath then
            checkKeys "profile ${id}" profileFields (loadInventory inventoryPath)
          else
            { };
      in
      {
        name = id;
        value = {
          standalone = checkKeys "profile ${id}.standalone" standaloneFields (entry.standalone or { });
          includes = entry.includes or [ ];
          module = resolveModule {
            label = "profile ${id}";
            inherit entry;
            canonical = profilesDir + "/${id}/default.nix";
            required = true;
          };
        };
      }
    ) profileIds
  );

  profile =
    id:
    profiles.${id}
      or (throw "feltnerm: shared home profile '${id}' not found under ${toString profilesDir}");

  # --- hosts --------------------------------------------------------------
  hostFields = [
    "system"
    "hostName"
    "includes"
    "module"
    "users"
  ];
  userFields = [
    "userName"
    "classes"
    "includes"
    "module"
    "home"
    "acceptHostContent"
  ];
  homeFields = [
    "profile"
    "module"
    "includes"
  ];

  # A class directory is any top-level directory but the profiles directory.
  classNames = builtins.filter (name: name != profilesDirName) (dirEntries root);

  hostIdsIn =
    class:
    let
      classDir = root + "/${class}";
    in
    builtins.filter (id: builtins.pathExists (classDir + "/${id}/inventory.nix")) (dirEntries classDir);

  mkUser =
    class: id: uid: raw:
    let
      user = checkKeys "user ${uid}@${id}" userFields raw;
      home = user.home or null;
      homeEnabled = home != null;
      homeSpec = if homeEnabled then checkKeys "user ${uid}@${id}.home" homeFields home else { };
      userName = user.userName or uid;
      classes = user.classes or (if homeEnabled then [ "homeManager" ] else [ "user" ]);
      profileName = if homeEnabled then homeSpec.profile or uid else null;
      shared = if profileName == null then null else profile profileName;
      localHomeModule =
        if homeEnabled then
          resolveModule {
            label = "home ${uid}@${id}";
            entry = homeSpec;
            canonical = root + "/${class}/${id}/${homeModuleDirName}/${uid}.nix";
            required = false;
          }
        else
          null;
      includes =
        (user.includes or [ ])
        ++ (if shared == null then [ ] else shared.includes)
        ++ lib.optional (shared != null && shared.module != null) {
          homeManager.imports = [ shared.module ];
        }
        ++ lib.optional (localHomeModule != null) {
          homeManager.imports = [ localHomeModule ];
        }
        ++ (if homeEnabled then homeSpec.includes or [ ] else [ ]);
    in
    {
      inherit userName classes includes;
    };

  mkHostEntry =
    class: id:
    let
      inventoryPath = root + "/${class}/${id}/inventory.nix";
      entry = checkKeys "host ${class}/${id}" hostFields (loadInventory inventoryPath);
      system = entry.system or (throw "feltnerm: host ${class}/${id}: 'system' is required");
      users = entry.users or { };
      # Opt-in: only accounts that set `acceptHostContent = true` forward their
      # user-scoped OS content to the host (via Den's `user-aspects` battery).
      # The built-in `user`/`homeManager` routes and native `user/<id>.nix`
      # imports are unaffected.
      accepted = builtins.filter (uid: users.${uid}.acceptHostContent or false) (
        builtins.attrNames users
      );
      userEntries = lib.mapAttrs (mkUser class id) users;
      userModuleOf =
        uid: raw:
        resolveModule {
          label = "user ${uid}@${id}";
          entry = raw;
          canonical = root + "/${class}/${id}/${userModuleDirName}/${uid}.nix";
          required = false;
        };
      module = resolveModule {
        label = "host ${id}";
        inherit entry;
        canonical = root + "/${class}/${id}/default.nix";
        required = true;
      };
      moduleImport =
        modulePath:
        lib.optional (modulePath != null) {
          ${class}.imports = [ modulePath ];
        };
      includes =
        moduleImport module
        ++ lib.concatLists (lib.mapAttrsToList (uid: raw: moduleImport (userModuleOf uid raw)) users)
        ++ (entry.includes or [ ])
        ++ lib.optional (accepted != [ ]) (den.batteries.user-aspects { users = accepted; });
    in
    {
      hostName = entry.hostName or id;
      inherit includes;
      users = userEntries;
      inherit system;
    };

  discoveredHosts = builtins.foldl' (
    acc: class:
    builtins.foldl' (
      acc: id:
      let
        host = mkHostEntry class id;
        inherit (host) system;
      in
      assert
        classChecked class system
        || throw "feltnerm: host ${class}/${id}: system '${system}' does not match class '${class}'";
      acc
      // {
        ${system} = (acc.${system} or { }) // {
          ${id} = removeAttrs host [ "system" ];
        };
      }
    ) acc (hostIdsIn class)
  ) { } classNames;

  # --- standalone homes ---------------------------------------------------
  standaloneHomes = builtins.foldl' (
    acc: id:
    let
      p = profile id;
      inherit (p) standalone;
      systems = standalone.systems or [ ];
      userName = standalone.userName or id;
      includes =
        p.includes
        ++ (standalone.includes or [ ])
        ++ lib.optional (p.module != null) { homeManager.imports = [ p.module ]; };
    in
    builtins.foldl' (
      acc: system:
      acc
      // {
        ${system} = (acc.${system} or { }) // {
          ${id} = {
            inherit userName includes;
          };
        };
      }
    ) acc systems
  ) { } profileIds;
in
{
  den.hosts = discoveredHosts;
  den.homes = standaloneHomes;
}
