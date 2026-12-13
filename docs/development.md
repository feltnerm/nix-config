# Development

```sh
# Enter dev shell
nix develop

# Update inputs and commit lockfile
nix flake update --commit-lock-file
```

### Formatting & Checks
```sh
# Run flake checks
nix flake check

# Format with treefmt
nix fmt
```

### Packages
```sh
# Build a package
nix build .#<pkg>
# Run the built binary (if applicable)
./result/bin/<pkg>
```

## VM Development

See the [VM guide](./vms.md) for detailed VM build/run instructions.
