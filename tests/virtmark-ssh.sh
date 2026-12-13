#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
  echo "Usage: $0 <vm-build-result> <console-log>" >&2
  exit 2
fi

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
vm=$(realpath -- "$1")
console_log=$(realpath -- "$2")
port=${VIRTMARK_SSH_PORT:-2222}
workdir=$(mktemp -d)
vm_pid=

# Called by the EXIT trap.
# shellcheck disable=SC2329
cleanup() {
  local status=$?
  if [[ -n $vm_pid ]]; then
    # Stop the entire session's process group, including QEMU and virtiofsd.
    kill -TERM -- "-$vm_pid" 2>/dev/null || true
    for _ in {1..5}; do
      kill -0 -- "-$vm_pid" 2>/dev/null || break
      sleep 1
    done
    kill -KILL -- "-$vm_pid" 2>/dev/null || true
    wait "$vm_pid" 2>/dev/null || true
  fi
  if ((status != 0)); then
    if [[ -s $workdir/ssh.log ]]; then
      echo 'Last SSH attempt:' >&2
      cat "$workdir/ssh.log" >&2
    fi
    if [[ -f $console_log ]]; then
      echo "Guest console (last 100 lines; full log: $console_log):" >&2
      tail -n 100 "$console_log" >&2
    fi
  fi
  rm -rf -- "$workdir"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

ssh-keygen -q -t ed25519 -N '' -f "$workdir/id_ed25519"
# Exercise the dev shell helper outside the repository root.
(
  source "$repo/scripts/devshell-vm.sh"
  cd "$workdir"
  seed-cloud-init mark id_ed25519.pub seed.iso
)

# Keep the disk and launcher scratch files isolated from other VM runs.
export NIX_DISK_IMAGE="$workdir/virtmark.qcow2" TMPDIR="$workdir" USE_TMPDIR=1
export QEMU_NET_OPTS="hostfwd=tcp:127.0.0.1:$port-:22" QEMU_OPTS=''
export QEMU_KERNEL_PARAMS='console=ttyS0,115200n8 systemd.show_status=1'
# The positional arguments are expanded by the new session's Bash.
# shellcheck disable=SC2016
setsid bash -c 'source "$1"; shift; run-vm "$@"' bash \
  "$repo/scripts/devshell-vm.sh" "$vm" -nographic -monitor none -cdrom "$workdir/seed.iso" \
  >"$console_log" 2>&1 &
vm_pid=$!

# Wait for cloud-init to install this run's key, not just for sshd to listen.
deadline=$((SECONDS + 300))
while ((SECONDS < deadline)); do
  if ! kill -0 "$vm_pid" 2>/dev/null; then
    echo 'VM launcher exited before SSH was ready.' >&2
    exit 1
  fi
  # Expand the command substitutions in the guest, not on the host.
  # shellcheck disable=SC2016
  if timeout 8s ssh -F /dev/null -p "$port" -i "$workdir/id_ed25519" \
    -o BatchMode=yes -o ConnectTimeout=3 -o IdentitiesOnly=yes -o IdentityAgent=none \
    -o PreferredAuthentications=publickey -o StrictHostKeyChecking=accept-new \
    -o "UserKnownHostsFile=$workdir/known_hosts" -o GlobalKnownHostsFile=/dev/null \
    mark@127.0.0.1 'test "$(id -un)" = mark && test "$(hostname)" = virtmark' \
    >"$workdir/ssh.log" 2>&1; then
    echo 'virtmark booted and accepted the cloud-init key over SSH.'
    exit 0
  fi
  sleep 2
done

echo 'Timed out waiting for SSH on virtmark.' >&2
exit 1
