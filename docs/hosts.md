# Hosts

Generic instructions for adding, installing, and maintaining NixOS hosts in this repo.

## Overview
- Hosts live under `configs/nixos/<host>/`
- Common options and modules in `modules/nixos/*`
- Each host declares itself in `configs/<class>/<host>/inventory.nix`; see [Configuration layout](configuration.md) for the schema and discovery rules

## Add a New Host
1. Create `configs/nixos/<host>/default.nix` with the host's settings and hardware imports, including disko if needed. The Den compatibility layer already imports the common modules.
2. Create `configs/nixos/<host>/inventory.nix` declaring `system` and the aspects the host selects. Add accounts under `users.<name>`; set `home = { }` for users whose Home Manager profile the host should manage. See the [Configuration layout](configuration.md) for the full schema.
3. Add the corresponding `user/<name>.nix` and, for integrated homes, `home/<name>.nix`. See the [home guide](homes.md).
4. `git add` the new files, then build without activating: `nix build '.#nixosConfigurations.<host>.config.system.build.toplevel'`.
5. Add any host-specific notes to the host's `README.md`.

## Install (Generic)
```bash
# Partition and mount (example ext4)
DISK=/dev/nvme0n1
parted "$DISK" -- mklabel gpt
parted "$DISK" -- mkpart ESP fat32 1MiB 512MiB; parted "$DISK" -- set 1 esp on
parted "$DISK" -- mkpart swap linux-swap 512MiB 8.5GiB
parted "$DISK" -- mkpart root ext4 8.5GiB 100%
mkfs.vfat -n BOOT ${DISK}p1
mkswap -L swap ${DISK}p2
mkfs.ext4 -L nixos ${DISK}p3
swapon /dev/disk/by-label/swap
mount /dev/disk/by-label/nixos /mnt
mkdir -p /mnt/boot
mount /dev/disk/by-label/BOOT /mnt/boot

# Install via flake
cd /mnt
sudo git clone https://github.com/feltnerm/nix-config
cd nix-config
sudo nixos-install --flake .#<host>
```

## Disko/ZFS (optional)
```bash
nix run github:nix-community/disko -- --mode zap_create_mount configs/nixos/<host>/hardware.nix
```
Verify by-id device paths before running.

## Post-Install Tasks
- Network: ensure connectivity (NetworkManager)
- Audio: PipeWire functioning
- GUI: Hyprland scaling/touchpad settings as needed
- Bluetooth: optional enablement

## Maintenance
- Rebuild: `sudo nixos-rebuild switch --flake .#<host>`
- Update inputs: `nix flake update`
- Input pins are recorded in `flake.lock`.

## Notes
- Keep host README focused on specific quirks/tweaks (hardware, layout, roles)
- Use an [upstream NixOS installer ISO](https://nixos.org/download/#nixos-iso) for hardware installs; this flake does not publish installer images.
- For virtual machine testing, see the [VM guide](vms.md).
