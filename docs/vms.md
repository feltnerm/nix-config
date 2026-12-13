# VMs

`virtmark` is the test VM used by CI. It is declared in [`configs/nixos/virtmark/inventory.nix`](../configs/nixos/virtmark/inventory.nix), with settings in `configs/nixos/virtmark/`. It still has two native NixOS build targets:

- `vm`: boots directly into the NixOS kernel (used in PR and main CI).
- `vmWithBootLoader`: boots through the guest bootloader.

## Build and run

From the repository root on an `x86_64-linux` build host:

```sh
nix develop .#vm
build-vm virtmark vm
run-vm
```

Use `build-vm virtmark vmWithBootLoader` to test the bootloader instead. Without the dev shell, build and run directly:

```sh
nix build .#nixosConfigurations.virtmark.config.system.build.vm
./result/bin/run-virtmark-vm
```

The build result is a directory containing a generated QEMU launcher, not a standalone disk image. `run-vm` defaults to `./result`; pass another build result as the first argument and any extra QEMU arguments after it.

## SSH access

Create a cloud-init seed ISO containing your public key and attach it when starting the guest:

```sh
seed-cloud-init mark ~/.ssh/id_ed25519.pub seed.iso
QEMU_NET_OPTS=hostfwd=tcp:127.0.0.1:2222-:22 run-vm ./result -cdrom seed.iso
```

The seed accepts one plain SSH public key and a non-root Linux username. It disables password logins and grants the seeded user passwordless sudo in the guest. Use it only for VMs you control.

After the guest starts, connect from another terminal with `ssh -p 2222 mark@localhost`.

## Boot and SSH smoke test

VM CI runs the smoke test after building `virtmark` on pull requests that
change Nix inputs or configuration, the VM helpers, or the smoke test. You can
also run it on demand from the `virtmark boot and SSH` workflow. It boots the
`vm` target with a fresh disk and an ephemeral cloud-init SSH key, logs in as
`mark`, and saves the guest console on failure. Main-branch VM CI remains
build-only, and the smoke test does not cover `vmWithBootLoader`.

To run the same test locally on Linux:

```sh
nix build --no-update-lock-file --no-write-lock-file .#nixosConfigurations.virtmark.config.system.build.vm
nix develop --no-update-lock-file --no-write-lock-file .#vm -c \
  bash tests/virtmark-ssh.sh ./result /tmp/virtmark-console.log
```

The test forwards SSH on loopback port `2222`. Set `VIRTMARK_SSH_PORT` if that
port is already in use.
