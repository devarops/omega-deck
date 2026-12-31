SHELL := /bin/bash
.DEFAULT_GOAL := help
.PHONY: create setup check destroy help

create:
	@./scripts/create.sh

setup:
	@./scripts/setup.sh

check:
	@./scripts/check.sh

destroy:
	@./scripts/destroy.sh

help:
	@printf '%s\n' \
		'Omega Deck control targets:' \
		'  make create   Launch the Multipass VM (no Ansible).' \
		'  make setup    Provision the Omega Deck environment with Ansible.' \
		'  make check    Run diagnostics against the running VM.' \
		'  make destroy  Delete the Multipass VM.'
