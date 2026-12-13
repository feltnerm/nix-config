#!/usr/bin/env bash
set -euo pipefail

# Create a cloud-init seed ISO for injecting SSH keys and user config.
# Usage:
#   scripts/cloud-init-seed.sh <username> <ssh_pubkey_file> [output_iso]
# Example:
#   scripts/cloud-init-seed.sh mark ~/.ssh/id_ed25519.pub seed.iso

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <username> <ssh_pubkey_file> [output_iso]" >&2
  exit 1
fi

USERNAME="$1"
PUBKEY_FILE="$2"
OUTPUT_ISO="${3:-seed.iso}"

if [[ ! $USERNAME =~ ^[a-z_][a-z0-9_-]{0,31}$ || $USERNAME == root ]]; then
  echo "Expected a non-root Linux account name (1–32 letters, digits, underscores, or hyphens; start with a lowercase letter or underscore)." >&2
  exit 1
fi

if [[ ! -f $PUBKEY_FILE || ! -r $PUBKEY_FILE ]]; then
  echo "Cannot read SSH public key file: $PUBKEY_FILE" >&2
  exit 1
fi

if ! command -v cloud-localds >/dev/null 2>&1; then
  echo "cloud-localds not found. Use nix develop .#vm or install cloud-utils." >&2
  exit 1
fi

if ! command -v ssh-keygen >/dev/null 2>&1; then
  echo "ssh-keygen not found. Use nix develop .#vm or install OpenSSH." >&2
  exit 1
fi

# Accept one plain public key. Drop the comment rather than embedding it in YAML.
mapfile -t lines <"$PUBKEY_FILE"
if ((${#lines[@]} != 1)); then
  echo "Expected exactly one SSH public key in: $PUBKEY_FILE" >&2
  exit 1
fi
read -r key_type key_blob _ <<<"${lines[0]}"
if [[ ! $key_type =~ ^[a-zA-Z0-9@._+-]+$ || ! $key_blob =~ ^[a-zA-Z0-9+/]+=*$ ]] ||
  ! ssh-keygen -l -f - <<<"$key_type $key_blob" >/dev/null 2>&1; then
  echo "Invalid SSH public key: $PUBKEY_FILE" >&2
  exit 1
fi

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

cat >"$WORKDIR/user-data" <<EOF
#cloud-config
users:
  - name: '$USERNAME'
    lock_passwd: true
    ssh_authorized_keys:
      - '$key_type $key_blob'
    sudo: 'ALL=(ALL) NOPASSWD:ALL'
    shell: /run/current-system/sw/bin/zsh
ssh_pwauth: false
EOF

touch "$WORKDIR/meta-data"

cloud-localds -- "$OUTPUT_ISO" "$WORKDIR/user-data" "$WORKDIR/meta-data"

echo "Seed ISO created: $OUTPUT_ISO"
