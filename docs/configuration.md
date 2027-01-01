# Configuration layout

`configs/` is the inventory. The flake discovers hosts and home profiles by
walking that tree, so adding a machine or a reusable home is a local change:
no central registry to edit. The adapter in
[`flake/den/inventory.nix`](../flake/den/inventory.nix) validates each
declaration and turns it into Den's `den.hosts` / `den.homes` registries.

Because the tree is read at evaluation time, Nix only sees files tracked by
git. `git add` a new `inventory.nix`, module, or profile before building.

## Layout

```
configs/
  home/<profile>/            # shared Home Manager profiles
    default.nix              # native Home Manager module (optional with module = null)
    inventory.nix            # shared aspects + standalone publication
  nixos/<host>/              # host class is the directory name
    inventory.nix            # host declaration (required)
    default.nix              # native NixOS module (required unless module = null)
    user/<id>.nix            # native account module (optional)
    home/<id>.nix            # host-specific integrated Home Manager module (optional)
  darwin/<host>/             # same shape, darwin class
```

Only leaf `inventory.nix` files declare entities. Hardware, disk, and helper
files are imported by the native modules, never discovered on their own.

## Selecting aspects

Features live under `den.aspects`, named for what they add. A nested name
distinguishes a smaller choice from a larger one or a variant:

- `shell.default` is the everyday shell; `shell.full` adds the broader
toolkit. `shell.account` sets the OS login shell and is not needed for either.
- `desktop.system` enables the host desktop services; `desktop.profile` configures
the user's desktop. `laptop.power` is separate from `bluetooth`.
- `developer` bundles the editor, configured Git/GitHub CLI/Jujutsu, and
EditorConfig defaults; add `developer.ai` for AI tooling. The local inference
runtime is `feltnerm.local-ai` (with `feltnerm.ai` kept as an alias).

Selecting a parent does not select its children. Put system aspects in the
host's `includes`, account aspects in `users.<id>.includes`, and per-host Home
Manager aspects in `users.<id>.home.includes`. Put shared Home Manager aspects
in the shared profile's `includes` instead.

## Host schema

```nix
# configs/nixos/markbook/inventory.nix
{ den, inputs, lib, ... }:
{
  system = "x86_64-linux";           # required
  hostName = "markbook";              # optional, defaults to the directory name
  includes = [                        # optional Den aspects / inline modules
    { nixos.imports = [ inputs.hardware.nixosModules.apple-macbook-pro-11-1 ]; }
    den.aspects.laptop.power
  ];
  # module = ./custom.nix;           # optional override
  # module = null;                    # skip the native module (aspect-only host)
  users.mark = {                      # optional; only listed users exist
    home = { };                       # enable an integrated Home Manager profile
    includes = [ den.aspects.shell.account ];
  };
}
```

| Field | Default | Meaning |
| --- | --- | --- |
| `system` | required | Platform system; must match the class directory. |
| `hostName` | directory name | OS hostname. |
| `includes` | `[ ]` | Den aspects and inline modules selected for the host. |
| `module` | `./default.nix` | Native host module. `null` skips it; a path replaces it. |
| `users` | `{ }` | Accounts managed on this host. |

## User schema

| Field | Default | Meaning |
| --- | --- | --- |
| `userName` | entry key | Login name. Convention paths key off the directory name, not this. |
| `classes` | `[ "homeManager" ]` when `home` is set, else `[ "user" ]` | Den classes for the account. |
| `includes` | `[ ]` | Aspects and inline modules for the account. |
| `module` | `./user/<id>.nix` | Native OS account module. Missing file is fine; `null` skips it. |
| `home` | omitted / `null` | Integrated Home Manager. |
| `acceptHostContent` | `true` | Whether this account's user-scoped OS content reaches the host. |

`home` is itself a small attrset:

| `home.` field | Default | Meaning |
| --- | --- | --- |
| `profile` | entry key | Shared profile under `configs/home/`. `null` uses a local-only home. |
| `module` | `./home/<id>.nix` | Host-specific home module. Missing file is fine; `null` skips it. |
| `includes` | `[ ]` | Extra home aspects for this account on this host. |

The shared profile contributes its `includes`, its `default.nix`, and the
host-specific `home/<id>.nix` on top. A host-specific module is only loaded for
that account on that host, so the same profile can be refined per machine.

## Shared home profiles

```nix
# configs/home/mark/inventory.nix
{ den, ... }:
{
  includes = [ den.aspects.shell.full den.aspects.editor ];  # optional
  # module = ./default.nix;           # default; null for an aspect-only profile
  standalone = {
    systems = [ "x86_64-linux" "aarch64-darwin" ];   # omit or [] to reuse only
    userName = "mark";                                # optional, defaults to the profile id
    includes = [ ];                                   # optional extra aspects
  };
}
```

A profile is reusable by any host's integrated home. It publishes a top-level
`homeConfigurations` output only for the systems in `standalone.systems`; an
empty list leaves it unpublished. The native module is
`configs/home/<profile>/default.nix`.

## Module overrides

One rule for every layer:

- omitted `module` uses the canonical path above;
- an explicit path replaces it;
- `null` skips the layer;
- a missing canonical file is an error for hosts and profiles, and is fine for
  accounts and host-specific homes;
- a missing explicit path is always an error.

Native Nix option priorities decide which setting wins. Importing a host or
home module does not by itself override `mkDefault` values elsewhere.

## Validation

The adapter rejects unknown fields, a `system` that does not match the class
directory, missing required host/profile modules, missing explicit module
paths, and references to undeclared profiles. Den's schemas stay strict for
hosts, so field typos fail at evaluation.

See the [host guide](hosts.md), the [home guide](homes.md), and the
[VM guide](vms.md) for task-level instructions.
