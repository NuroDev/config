.PHONY: agents assets default dock dotfiles drift install npm prune

PLAYBOOK = ansible-playbook playbook.yml $(if $(DEVICE),--extra-vars device=$(DEVICE))

default:
	$(PLAYBOOK) --ask-become-pass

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

# Commands that Ansible runs have no TTY, so brew and sudo prompt here.
prune:
	$(PLAYBOOK) --tags prune
	PATH="$$(brew --prefix)/opt/rustup/bin:$$PATH" brew bundle cleanup \
		--file=Brewfile --formula --cask --tap --mas --cargo
