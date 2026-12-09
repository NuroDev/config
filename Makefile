.PHONY: agents default dock dotfiles install npm

default:
	ansible-playbook playbook.yml --ask-become-pass

agents:
	ansible-playbook playbook.yml --tags agents

dock:
	ansible-playbook playbook.yml --tags dock
	killall Dock

dotfiles:
	ansible-playbook playbook.yml --tags dotfiles

install:
	ansible-galaxy install -r requirements.yml

npm:
	ansible-playbook playbook.yml --tags npm
