# Homes

Each host declares its own accounts in [`configs/<class>/<host>/inventory.nix`](../configs/nixos/codemonkey/inventory.nix); shared profiles live under `configs/home/<profile>/`. See the [Configuration layout](configuration.md) for the full schema.

## Standalone homes

The two `mark` profiles are published at the top level. Use the selector for your platform:

```sh
home-manager switch --flake '.#mark@x86_64-linux'    # Linux
home-manager switch --flake '.#mark@aarch64-darwin'  # Apple Silicon
```

Use `home-manager build` in place of `switch` to build without activating. The former `legacyPackages.<system>.homeConfigurations.mark` outputs have been removed.

To add a standalone profile, create `configs/home/<profile>/default.nix` (the native Home Manager module) and `configs/home/<profile>/inventory.nix`, and list the systems to publish under `standalone.systems`. Den appends `@<system>` to the output names when the same name is published on more than one system. See the [Configuration layout](configuration.md) for the profile schema.

## Integrated homes

Declare the user under `users` in the host's `inventory.nix` with `home = { }` (or `home.profile` to select another profile). Rebuild the host to activate its integrated home; it is not a separate standalone output.

```sh
sudo nixos-rebuild switch --flake '.#markbook'
```

On a declared Darwin host, use `darwin-rebuild switch --flake '.#<host>'` instead. No Darwin host is currently declared in this flake.
