#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_multipass

if vm_exists; then
  echo "Omega Deck VM '$VM_NAME' already exists." >&2
  echo "Reconnect to it, or run 'make --directory control destroy' to remove it." >&2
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
pubkey_base64="$(base64 --wrap=0 "${SSH_KEY}.pub")"
multipass exec "$VM_NAME" -- bash -c "
  set -o errexit
  umask 077
  mkdir --parents /home/ubuntu/.ssh
  echo '${pubkey_base64}' | base64 --decode >> /home/ubuntu/.ssh/authorized_keys
"

echo "VM '${VM_NAME}' created at $(vm_ipv4)."
