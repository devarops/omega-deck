#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_multipass
require_key
require_ssh_agent
require_running_vm

run_playbook setup.yml "$IP"

echo "Cloning the journal repository with the forwarded SSH agent..."
ssh -A \
  -i "$SSH_KEY" \
  -o StrictHostKeyChecking=no \
  -o UserKnownHostsFile=/dev/null \
  "omega@${IP}" 'bash -s' <<'REMOTE'
set -euo pipefail
repo="$HOME/repositorios/b00d02_free_writing_2023"
mkdir -p "$HOME/repositorios"
if [ -d "$repo/.git" ]; then
  git -C "$repo" fetch origin develop
  git -C "$repo" checkout develop
  git -C "$repo" pull --ff-only origin develop
else
  git clone --branch develop --single-branch \
    git@github.com:devarops/b00d02_free_writing_2023.git "$repo"
fi
REMOTE

echo "Omega Deck environment provisioned in VM '${VM_NAME}'."
