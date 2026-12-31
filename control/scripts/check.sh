#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_multipass
require_key
require_running_vm

run_playbook check.yml "$IP"

echo "Omega Deck environment check passed in VM '${VM_NAME}'."
