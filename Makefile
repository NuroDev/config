.PHONY: agents assets default dock dotfiles drift install npm packages prune system

PLAYBOOK = ansible-playbook playbook.yml $(if $(DEVICE),--extra-vars device=$(DEVICE))

# sudo -A skips Touch ID, see tasks/touch-id.yml. SUDO_ASKPASS is set only for
# Ansible's own sudo calls because the helper cannot answer Homebrew's.
PLAYBOOK_SUDO = ANSIBLE_BECOME_EXE='SUDO_ASKPASS="$(CURDIR)/scripts/askpass.sh" sudo' \
	ANSIBLE_BECOME_FLAGS='-H -A' \
	$(PLAYBOOK) --ask-become-pass

default:
	$(PLAYBOOK_SUDO)

agents:
	$(PLAYBOOK) --tags agents

assets:
	$(PLAYBOOK) --tags assets

dock:
	$(PLAYBOOK) --tags dock
	killall Dock

dotfiles:
	$(PLAYBOOK) --tags dotfiles

drift:
	$(PLAYBOOK) --tags drift

install:
	ansible-galaxy install -r requirements.yml

npm:
	$(PLAYBOOK) --tags npm

packages:
	$(PLAYBOOK_SUDO) --tags packages

# Commands that Ansible runs have no TTY, so brew and sudo prompt here.
prune:
	$(PLAYBOOK) --tags prune
	PATH="$$(brew --prefix)/opt/rustup/bin:$$PATH" brew bundle cleanup \
		--file=Brewfile --formula --cask --tap --mas --cargo

system:
	$(PLAYBOOK) --tags system
