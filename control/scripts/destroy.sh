#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_multipass

if ! vm_exists; then
  echo "No VM named '$VM_NAME' exists."
  exit 0
fi

multipass delete "$VM_NAME"
multipass purge
echo "VM '$VM_NAME' destroyed."
