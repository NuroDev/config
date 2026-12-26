.PHONY: agents assets default dock dotfiles install npm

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

install:
	ansible-galaxy install -r requirements.yml

npm:
	$(PLAYBOOK) --tags npm
