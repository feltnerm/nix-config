# Homes

[Den's inventory](../flake/den/inventory.nix) declares both standalone homes and the users whose homes are managed by a host. Both use `configs/home/<user>/default.nix`; integrated users also load `configs/<class>/<host>/home/<user>.nix`. See [Den conventions](den-conventions.md) for fallback paths and per-layer opt-outs.

## Standalone homes

The two `mark` profiles are published at the top level. Use the selector for your platform:

```sh
home-manager switch --flake '.#mark@x86_64-linux'    # Linux
home-manager switch --flake '.#mark@aarch64-darwin'  # Apple Silicon
```

Use `home-manager build` in place of `switch` to build without activating. The former `legacyPackages.<system>.homeConfigurations.mark` outputs have been removed.

To add a standalone profile, declare `den.homes.<system>.<name>` in the inventory and add its shared home module. Den appends `@<system>` to the output names when the same name is declared on more than one system.

## Integrated homes

Declare the user under `den.hosts.<system>.<host>.users` with `classes = [ "homeManager" ];`. Rebuild the host to activate its integrated home; it is not a separate standalone output.

```sh
sudo nixos-rebuild switch --flake '.#markbook'
```

On a declared Darwin host, use `darwin-rebuild switch --flake '.#<host>'` instead. No Darwin host is currently declared in this flake.
