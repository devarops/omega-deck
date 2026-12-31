#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_multipass

if vm_exists; then
  echo "Omega Deck VM '$VM_NAME' already exists." >&2
  echo "Reconnect to it, or run 'make -C control destroy' to remove it." >&2
  exit 1
fi

require_key

echo "Creating Ubuntu ${UBUNTU_RELEASE} VM '${VM_NAME}' (${VM_CPUS} CPU, ${VM_MEMORY} RAM, ${VM_DISK} disk)..."
multipass launch "$UBUNTU_RELEASE" \
  --name "$VM_NAME" \
  --cpus "$VM_CPUS" \
  --memory "$VM_MEMORY" \
  --disk "$VM_DISK"

echo "Waiting for cloud-init..."
multipass exec "$VM_NAME" -- cloud-init status --wait

echo "Authorizing the control-node SSH key for the ubuntu user..."
multipass transfer "${SSH_KEY}.pub" "${VM_NAME}:/tmp/omega-deck-ubuntu.pub"
multipass exec "$VM_NAME" -- bash -c '
  umask 077
  mkdir -p "$HOME/.ssh"
  cat /tmp/omega-deck-ubuntu.pub >> "$HOME/.ssh/authorized_keys"
  rm -f /tmp/omega-deck-ubuntu.pub
'

echo "VM '${VM_NAME}' created at $(vm_ipv4)."
