# Config

This repository holds the configuration files and scripts I use to set up a new macOS device.

The project uses [Ansible](https://www.ansible.com/) to configure my macOS devices with a single playbook and some community-made roles and collections.

## What I use

- [Dia](https://www.diabrowser.com/) is my preferred browser
- [Raycast](https://www.raycast.com/) instead of Spotlight
- [Ghostty](https://ghostty.org/) as my terminal
- zsh with [oh-my-zsh](https://ohmyz.sh/) and its plugins as my shell
- [Claude Code](https://claude.com/product/claude-code) for AI tooling
- [Vite+](https://viteplus.dev/) through Homebrew to manage Node.js versions
- [Yaak](https://yaak.app/) makes API requests
- [OrbStack](https://orbstack.dev/) runs my local containers

## Configuration

The playbook reads its variables from two places, and `tasks/config.yml` merges them before anything else runs:

- `config/defaults/*.yml` holds the config that every device shares.
- `config/devices/<device>/*.yml` holds the config for one device.

A device file sets only what differs from the defaults. Where both set the same variable, lists are joined with duplicates dropped, mappings are merged key by key, and any other device value replaces the default. This example adds one cask to the shared list:

```yaml
# config/devices/workbook/homebrew.yml
---
homebrew_cask_apps:
  - orbstack
```

A device cannot remove an entry that the defaults list. An entry that only some devices want belongs in the files of those devices.

The device is the lowercased hostname, so the device `workBook` reads `config/devices/workbook/`. Set `DEVICE` to read another directory, for example `make DEVICE=workbook`. The playbook stops with an error if the device has no directory.

To add a device, create `config/devices/<device>/` and name the files inside however you like. Git does not track an empty directory, so keep a `.gitkeep` file in it until the device has a config file of its own.

## Dotfiles

The playbook clones the [dotfiles](https://github.com/nurodev/dotfiles) repository to `~/dotfiles` and links each file that `config/defaults/dotfiles.yml` lists into the home folder. Run `make dotfiles` to pull the latest dotfiles and refresh the links on their own. The pull stops with an error if `~/dotfiles` has uncommitted changes to tracked files or local commits that are not on `main`.

## AI tooling

The [dotfiles](https://github.com/nurodev/dotfiles) repository tracks the Claude Code instruction doc and skills under `.config/agents/`. `config/defaults/agents.yml` declares the Claude Code settings and plugins that symlinks cannot express, and `tasks/agents.yml` applies them. Run `make agents` to apply them on their own.

Claude Code rewrites its own `settings.json`, so `tasks/agents.yml` merges the declared keys over the existing file instead of replacing it.

## Node.js

Vite+ tracks the Node.js Current release through `vite_plus_nodejs_version: latest` in `config/defaults/npm.yml`. The playbook installs global tools with `vp install -g`. Vite+ manages npm and pnpm directly and replaces Corepack. The dotfiles shell setup loads the environment and completions that Vite+ generates.

## Get started

Before you use this project, complete these steps:

<details>

<summary>Install Xcode Command Line Tools</summary>

Every macOS device used for development needs the Xcode Command Line Tools. Install them with this command:

```zsh
xcode-select --install
```

</details>

---

<details>

<summary>Install Homebrew</summary>

Install [Homebrew](https://brew.sh/) with its install script:

```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

The script does not add Homebrew to the `$PATH` of the current shell. Add it with the command from the "Next steps" output of the script:

```zsh
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
```

New shells get Homebrew on their `$PATH` from the dotfiles shell setup after the playbook runs.

</details>

---

<details>

<summary>Install Ansible</summary>

Install Ansible with Homebrew:

```zsh
brew install ansible
```

`config/defaults/homebrew.yml` lists `ansible`, so later playbook runs keep it installed.

</details>

---

<details>

<summary>Clone the repository</summary>

With those tools installed, clone this repository:

```zsh
git clone https://github.com/nurodev/config.git ~/config
```

The Xcode Command Line Tools include `git`.

</details>

---

<details>

<summary>Install Ansible collections</summary>

This project depends on community-made Ansible collections and roles, such as `community.general`. Install them with the `install` target in the Makefile:

```zsh
cd ~/config && make install
```

</details>

---

<details>

<summary>Run the playbook</summary>

The playbook needs a directory for the device under `config/devices/`. See [Configuration](#configuration) to add one for a new device.

Run the playbook to configure the device:

```zsh
cd ~/config && make
```

After several minutes, the playbook finishes and the device is configured.

> [!NOTE]  
> If some Homebrew commands fail, you may need to agree to Xcode's license or fix another Homebrew issue. Run `brew doctor` to see if this is the case.

</details>

---

<details>

<summary>Manual steps</summary>

The playbook cannot automate everything. [MANUAL_SETUP.md](./MANUAL_SETUP.md) lists the steps to do by hand after the playbook finishes.

</details>

### Linux support

This branch supports macOS only. The `omarchy` branch holds an old Arch Linux and Hyprland setup that I no longer maintain.

### Credits

Thanks to [Jeff Geerling (@geerlingguy)](https://github.com/geerlingguy). His repository to set up a new macOS device for development, [`mac-dev-playbook`](https://github.com/geerlingguy/mac-dev-playbook), was a large help and a good source of information. I used it to give this project a similar structure, adapted to my own requirements.
