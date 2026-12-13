#!/usr/bin/env bash
# Helper functions for the feltnerm VM devshell
_feltnerm_vm_scripts=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || return

# build-vm <host> <output>
# output: vm or vmWithBootLoader
build-vm() {
  local host=${1:-}
  local output=${2:-}
  if [[ -z $host || -z $output ]]; then
    echo "Usage: build-vm <host> <output>" >&2
    echo "Examples:" >&2
    echo "  build-vm virtmark vmWithBootLoader" >&2
    echo "  build-vm virtmark vm" >&2
    return 1
  fi

  case "$output" in
  vm | vmWithBootLoader)
    nix build ".#nixosConfigurations.$host.config.system.build.$output"
    ;;
  *)
    echo "Unsupported VM output '$output'; use vm or vmWithBootLoader." >&2
    return 2
    ;;
  esac
}

seed-cloud-init() {
  "$_feltnerm_vm_scripts/cloud-init-seed.sh" "${1:-mark}" "${2:-$HOME/.ssh/id_ed25519.pub}" "${3:-seed.iso}"
}

run-vm() {
  local result=${1:-./result}
  if (($# > 0)); then
    shift
  fi
  local launchers=("$result"/bin/run-*-vm)
  if [[ ${#launchers[@]} -ne 1 || ! -x ${launchers[0]:-} ]]; then
    echo "Expected one executable VM launcher under $result/bin; build a VM first." >&2
    return 1
  fi
  "${launchers[0]}" "$@"
}
