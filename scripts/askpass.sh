#!/bin/sh
# Askpass helper that lets `sudo -A` use the password Ansible already has.
# sudo passes its prompt as $1. Ansible watches stderr for that prompt, then
# writes the become password to stdin.
printf '%s' "$1" >&2
IFS= read -r password
printf '%s\n' "$password"
