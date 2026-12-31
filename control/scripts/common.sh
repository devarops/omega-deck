#!/usr/bin/env bash
# Shared control-node helpers. This file runs on the laptop, never on the Omega.

set -o errexit -o nounset -o pipefail

CONTROL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_DIR="$(cd "$CONTROL_DIR/.." && pwd)"

VM_NAME="${OMEGA_DECK_VM_NAME:-omega-deck}"
UBUNTU_RELEASE="${OMEGA_DECK_UBUNTU_RELEASE:-26.04}"
VM_CPUS="${OMEGA_DECK_VM_CPUS:-1}"
VM_MEMORY="${OMEGA_DECK_VM_MEMORY:-512M}"
VM_DISK="${OMEGA_DECK_VM_DISK:-5G}"
SSH_KEY="${OMEGA_DECK_SSH_KEY:-$HOME/.ssh/id_ed25519}"

require_multipass() {
  if ! command -v multipass >/dev/null 2>&1; then
    echo "multipass is required on the control node." >&2
    exit 1
  fi
}

require_key() {
  if [ ! -f "$SSH_KEY" ] || [ ! -f "${SSH_KEY}.pub" ]; then
    echo "SSH key not found: $SSH_KEY and ${SSH_KEY}.pub" >&2
    exit 1
  fi
}

require_ssh_agent() {
  if ! ssh-add -l >/dev/null 2>&1; then
    echo "The SSH agent has no loaded identities; load the key used for GitHub." >&2
    exit 1
  fi
}

vm_exists() {
  multipass info "$VM_NAME" >/dev/null 2>&1
}

require_vm() {
  if ! vm_exists; then
    echo "No VM named '$VM_NAME' exists." >&2
    exit 1
  fi
}

vm_field() {
  multipass info "$VM_NAME" | awk -F': *' -v key="$1" '$1 == key { print $2; exit }'
}

vm_state() {
  vm_field State
}

vm_ipv4() {
  vm_field IPv4
}

require_running_vm() {
  require_vm
  local state
  state="$(vm_state)"
  if [ "$state" != "Running" ]; then
    echo "VM '$VM_NAME' is not running (state: ${state:-unknown})." >&2
    exit 1
  fi
  IP="$(vm_ipv4)"
  if [ -z "$IP" ]; then
    echo "Could not determine the IPv4 address of VM '$VM_NAME'." >&2
    exit 1
  fi
}

run_playbook() {
  local playbook="$1"
  local ip="$2"

  ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook \
    --inventory "${ip}," \
    --user ubuntu \
    --extra-vars "ansible_ssh_private_key_file=${SSH_KEY}" \
    --extra-vars "ansible_python_interpreter=/usr/bin/python3" \
    --extra-vars "omega_public_key_path=${SSH_KEY}.pub" \
    "$CONTROL_DIR/ansible/${playbook}"
}
