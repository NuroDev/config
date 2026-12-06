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

## AI tooling

The [dotfiles](https://github.com/nurodev/dotfiles) repository tracks the Claude Code instruction doc and skills under `.config/agents/`. `config/agents.yml` declares the Claude Code settings and plugins that symlinks cannot express, and `tasks/agents.yml` applies them. Run `make agents` to apply them on their own.

Claude Code rewrites its own `settings.json`, so `tasks/agents.yml` merges the declared keys over the existing file instead of replacing it.

If a real directory or file sits where a skill link goes in `~/.claude/skills`, the run stops and names the path. Move it aside, then run the playbook again.

### Capy Drive skills

Capy loads my pstack skills from `~/.capy/drive/user-ben-dixon/skills`. That copy is generated from `pstack/skills` in [cursor/plugins](https://github.com/cursor/plugins), at the commit that `capy_drive_skills` in `config/agents.yml` pins. Never edit those skills in the Drive by hand, because the next run overwrites them. To update them, set `ref` to a newer commit and run:

```zsh
cd ~/config && make capy-skills
```

Neither `make` nor `make agents` runs this step. Every device shares one Drive, so a device with an older checkout would roll the skills back to its own `ref`.

The run records the skills it writes in `.pstack-mirror.json` in the same folder, and it deletes only those. A skill I add to the folder by hand stays. If a hand-added skill has the same name as an upstream skill, the run stops and names it. On a device without Capy Drive, the run skips this step.

On the first run, Capy Drive may hold a large deletion for confirmation before it syncs the change.

## Node.js

Vite+ tracks the Node.js Current release through `vite_plus_nodejs_version: latest` in `config/npm.yml`. The playbook installs global tools with `vp install -g`. Vite+ manages npm and pnpm directly and replaces Corepack. The dotfiles shell setup loads the environment and completions that Vite+ generates.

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

`config/homebrew.yml` lists `ansible`, so later playbook runs keep it installed.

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
