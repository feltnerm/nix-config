# VMs

`virtmark` is the test VM used by CI. It has two native NixOS build targets:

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

After the guest starts, connect from another terminal with `ssh -p 2222 mark@localhost`.
