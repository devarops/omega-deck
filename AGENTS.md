# Omega Deck — Developer Manual

`README.md` is the User Manual: it describes the Omega Deck hardware and the
behavior the writer sees. This file is the Developer Manual for everyone who
maintains the Omega Deck provisioning.

The repo keeps two vocabularies:

- **Omega Deck provisioning** — the control-side automation in this repository.
- **Omega Deck environment** — the resulting configured machine: Ubuntu Server
  plus Neovim, journalot, configuration, and the omega user session.

The repo carries three documentation files: `README.md` (User Manual),
`AGENTS.md` (Developer Manual), and `TODO.md` (backlog).

## Public interface

The public interface is the `control/Makefile` targets:

- `make --directory control create` — launches the Multipass VM. It does not run Ansible
  or configure the environment. It refuses to run if the VM already exists.
- `make --directory control setup` — runs Ansible and all configuration steps after VM
  creation, including cloning the journal repository with the forwarded SSH
  agent. The VM must exist and be running.
- `make --directory control check` — diagnostics only. It runs the Ansible verification
  playbook against an already-running VM; it never creates, provisions, or
  destroys anything.
- `make --directory control destroy` — deletes the Multipass VM; a no-op if it does not
  exist.

The laptop `journal` alias lives in `../dotfiles`, not here. It composes the
controls: `create` → `setup` → SSH into `omega` with agent forwarding running
`omega-journal-session`. If the VM powered itself off after confirming sync,
the alias runs `destroy`; if the VM is still running after a failed sync, the
alias leaves it for recovery.

## Root and directory layout

Root is documentation only. Any executable code belongs in `control/` or
`target/`.

- `control/` — code that runs on the laptop/control node:
  - `Makefile` — public interface above.
  - `scripts/` — `create.sh`, `setup.sh`, `check.sh`, `destroy.sh`, and
    `common.sh`.
  - `ansible/` — `setup.yml` and `check.yml` playbooks.
- `target/` — files that land on or run on the Omega:
  - `target/home/` mirrors `/home/omega/`: `.gitconfig`, `.bash_profile`,
    `.config/nvim/omegadeck.lua`, `.config/journalot/config`.
  - `target/bin/omega-journal-session` installs to
    `/usr/local/bin/omega-journal-session`.

Never install Ansible or `make` on the Omega. Target-side scripts are plain
shell and execute on the Omega; control-side scripts always run on the laptop.
Future Omega-side scripts (aliases, cron jobs, sync jobs) belong in `target/`.
The Neovim profile is owned here and is no longer duplicated in `dotfiles`.

## Prerequisites (control node)

- Multipass, `ansible-core`, `make`, `git`, and OpenSSH.
- An SSH key at `$HOME/.ssh/id_ed25519` with the matching public key; override
  with `OMEGA_DECK_SSH_KEY`.
- The SSH agent loaded with the key authorized for GitHub; `setup` fails early
  if the agent has no identities.
- No secrets are stored in this repository. GitHub access uses the forwarded
  laptop SSH agent.

## Omega Deck environment contract

- **Base:** Ubuntu Server 26.04 LTS (`resolute`), no desktop; stock base left
  untouched in v1. Multipass VM: x86_64, 1 CPU, 512 MB RAM, 5 GB disk, named
  `omega-deck`.
- **Packages/software:** `neovim` from the Ubuntu apt archive (not snap),
  `git`, and journalot installed from the latest GitHub release at provisioning
  time to `/usr/local/bin/journal`. `locales` and `console-setup` are installed
  to implement the locale/keyboard requirements.
- **User:** `omega` owns the writing session and home directory. Provisioning
  runs as Multipass's `ubuntu` user with sudo. `omega` has the control-node SSH
  public key in `authorized_keys` and passwordless sudo only for
  `/usr/sbin/poweroff`.
- **Locale/timezone/keyboard:** `LANG=en_US.UTF-8`,
  `America/Los_Angeles`, keyboard `us` variant `altgr-intl` (crucial).
  Console font/display tuning is deferred to the hardware phase.
- **Git identity:** `target/home/.gitconfig` sets `Evaristo Rojas
  <evaristor@gmail.com>`.
- **Journalot config:** `target/home/.config/journalot/config` sets
  `AUTOSYNC=true`, `GIT_BRANCH=develop`,
  `JOURNAL_DIR="$HOME/repositorios/b00d02_free_writing_2023"`, and
  `EDITOR="nvim -u $HOME/.config/nvim/omegadeck.lua"`.
- **Journal repository:** cloned to
  `/home/omega/repositorios/b00d02_free_writing_2023`, SSH remote
  `git@github.com:devarops/b00d02_free_writing_2023.git`, branch `develop`.
- **Boot/session:** tty1 auto-logs in as `omega`; `.bash_profile` runs
  `omega-journal-session` on tty1 at boot. `omega-journal-session` runs
  `journal`. On exit it verifies the journal worktree is clean and local `HEAD`
  matches GitHub's branch; on success it powers off. On failure it prints a
  warning and drops to an `omega` shell; the user resolves the sync issue or
  cuts power manually. The Omega is either On or Off; there is no sleep or
  screen-blanking feature.
- **No duplication:** environment config lives only in `target/`. The dotfiles
  repository keeps only the laptop-side `journal` alias/function.

## Workflow

```shell
make --directory control create
make --directory control setup
make --directory control check     # while the VM is running
make --directory control destroy   # explicit cleanup
```

Typical loop:

1. `make --directory control create` launches the fresh constrained VM.
2. `make --directory control setup` provisions it and clones the journal.
3. While the VM is running, `make --directory control check` runs diagnostics from
   another terminal.
4. A successful writing session powers the VM off; control destroys it.
5. A failed sync keeps the VM running and drops to a shell for recovery; run
   `make --directory control destroy` only after you are done with it.

`create` refuses while a VM exists, so unsynced writing is never deleted
implicitly.

## Verification

There is no test suite or CI. Verification is:

- `make --directory control check` against a running VM, which asserts the environment
  contract above and runs a headless Neovim config-load smoke test.
- `bash -n control/scripts/*.sh target/bin/omega-journal-session` for shell
  syntax.
- `ansible-playbook --syntax-check control/ansible/setup.yml` and
  `ansible-playbook --syntax-check control/ansible/check.yml`.

## Deferred / out of scope for v1

- Provisioning or checking a physical Omega over SSH; per-device deploy keys
  (see `TODO.md`).
- Console font/display tuning for the 5-inch screen and boot-to-writing timing.
- Base Ubuntu slimming (for example snapd or unused services).
- Write-to-GitHub sync timing measurements.
- Any sleep/suspend feature.
