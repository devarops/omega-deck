#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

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
set -o errexit -o nounset -o pipefail
repo="$HOME/repositorios/b00d02_free_writing_2023"
mkdir --parents "$HOME/repositorios"
if [ -d "$repo/.git" ]; then
  (
    cd "$repo"
    git fetch origin develop
    git checkout develop
    git pull --ff-only origin develop
  )
else
  git clone --branch develop --single-branch \
    git@github.com:devarops/b00d02_free_writing_2023.git "$repo"
fi
REMOTE

echo "Omega Deck environment provisioned in VM '${VM_NAME}'."
