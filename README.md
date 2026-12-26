# Config

My macOS setup as code. One [Ansible](https://www.ansible.com/) playbook installs my apps and command-line tools, links my [dotfiles](https://github.com/nurodev/dotfiles), and applies my system settings. Every device shares the same defaults, and each one can add its own config on top.

Setting up a new device? Start with [Get started](#get-started).

## Usage

Run every command from `~/config`.

### Tasks

| Command         | What it does                                                                                                 |
| --------------- | ------------------------------------------------------------------------------------------------------------ |
| `make`          | Runs the whole playbook. Asks for your macOS password.                                                       |
| `make agents`   | Applies the Claude Code settings, skills, and plugins.                                                       |
| `make assets`   | Clones the private assets repository to `~/assets`. Needs your SSH key on GitHub.                            |
| `make dock`     | Sets the Dock items and their order, then restarts the Dock.                                                 |
| `make dotfiles` | Pulls the latest dotfiles and links them into the home folder.                                               |
| `make drift`    | Lists installed packages that the config does not declare. Removes nothing.                                  |
| `make install`  | Installs the Ansible roles and collections the playbook needs. Run it again when `requirements.yml` changes. |
| `make npm`      | Installs or updates Node.js, npm, pnpm, and the global npm packages.                                         |
| `make packages` | Installs missing Homebrew packages, App Store apps, and Cargo crates. Asks for your macOS password.          |
| `make prune`    | Lists the same packages as `make drift`, asks, then uninstalls them.                                         |
| `make system`   | Applies the macOS settings, then restarts the Dock, Finder, Mail, and Terminal.                              |

Everything else has no command of its own and only runs with `make`: the Xcode Command Line Tools, Oh My Zsh, the SSH key, and Touch ID for `sudo`.

### Devices

By default, the device is the lowercased hostname, so a Mac named `Personal-MacBook` uses `config/devices/personal-macbook/`. If the hostname does not match a directory, the playbook stops with an error. Set `DEVICE` to choose the device yourself:

| Task        | `personal-macbook`                      | `work-macbook`                      | `darkstar`                      |
| ----------- | --------------------------------------- | ----------------------------------- | ------------------------------- |
| Everything  | `make DEVICE=personal-macbook`          | `make DEVICE=work-macbook`          | `make DEVICE=darkstar`          |
| Claude Code | `make agents DEVICE=personal-macbook`   | `make agents DEVICE=work-macbook`   | `make agents DEVICE=darkstar`   |
| Assets      | `make assets DEVICE=personal-macbook`   | `make assets DEVICE=work-macbook`   | `make assets DEVICE=darkstar`   |
| Dock        | `make dock DEVICE=personal-macbook`     | `make dock DEVICE=work-macbook`     | `make dock DEVICE=darkstar`     |
| Dotfiles    | `make dotfiles DEVICE=personal-macbook` | `make dotfiles DEVICE=work-macbook` | `make dotfiles DEVICE=darkstar` |
| Drift       | `make drift DEVICE=personal-macbook`    | `make drift DEVICE=work-macbook`    | `make drift DEVICE=darkstar`    |
| Node.js     | `make npm DEVICE=personal-macbook`      | `make npm DEVICE=work-macbook`      | `make npm DEVICE=darkstar`      |
| Packages    | `make packages DEVICE=personal-macbook` | `make packages DEVICE=work-macbook` | `make packages DEVICE=darkstar` |
| Prune       | `make prune DEVICE=personal-macbook`    | `make prune DEVICE=work-macbook`    | `make prune DEVICE=darkstar`    |
| System      | `make system DEVICE=personal-macbook`   | `make system DEVICE=work-macbook`   | `make system DEVICE=darkstar`   |

`make install` is the same on every device, so it does not need `DEVICE`.

## Get started

1. Install the Xcode Command Line Tools, which include `git`:

   ```zsh
   xcode-select --install
   ```

2. Install [Homebrew](https://brew.sh/), then add it to the `$PATH` of the current shell. New shells get it from the dotfiles after the playbook runs.

   ```zsh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   eval "$(/opt/homebrew/bin/brew shellenv zsh)"
   ```

3. Install Ansible, which runs the playbook. The shared config also lists `ansible`, so `make prune` keeps it on every device.

   ```zsh
   brew install ansible
   ```

4. Clone this repository and install the Ansible roles and collections:

   ```zsh
   git clone https://github.com/nurodev/config.git ~/config
   cd ~/config && make install
   ```

5. If the device is new, [add a directory for it](#add-a-device).

6. Run the playbook, which takes several minutes. Replace `<device>` with a directory name from `config/devices/`:

   ```zsh
   make DEVICE=<device>
   ```

7. Follow [MANUAL_SETUP.md](./MANUAL_SETUP.md) for the steps the playbook cannot automate.

> [!NOTE]
> If some Homebrew commands fail, you may need to agree to Xcode's license or fix another Homebrew issue. Run `brew doctor` to see if this is the case.

## Configuration

The playbook reads its variables from two places, and `tasks/config.yml` merges them before anything else runs:

- `config/defaults/*.yml` holds the config that every device shares.
- `config/devices/<device>/*.yml` holds the config for one device.

A device file sets only what differs from the defaults. Where both set the same variable, lists are joined with duplicates dropped, mappings are merged key by key, and any other device value replaces the default. This example adds one cask to the shared list:

```yaml
# config/devices/personal-macbook/homebrew.yml
---
homebrew_cask_apps:
  - orbstack
```

A device cannot remove an entry that the defaults list. An entry that only some devices want belongs in the files of those devices.

### Add a device

Create `config/devices/<device>/` and name the files inside however you like. Git does not track an empty directory, so keep a `.gitkeep` file in it until the device has a config file of its own.

### Undeclared packages

If the config does not declare a package that is installed, a full `make` run ends with a warning that lists it. `make drift` runs only that check. The check covers Homebrew taps, formulae, and casks, App Store apps, Cargo crates, global npm packages, and Claude Code skills linked from the dotfiles. It does not cover VS Code extensions or Claude Code plugins.

If you remove a line from the config, the package stays installed and the next run lists it as undeclared. Add the package back to the config to keep it, or run `make prune` to uninstall it.

> [!WARNING]
> Check the device before you run `make prune`. With the wrong `DEVICE`, it offers to remove every package that only your real device declares.

`make prune` asks before it removes anything. Type `yes` to remove the npm packages and skill links. Homebrew then lists everything else, and you press `y` to remove it. If you press `n`, `make` reports an error and Homebrew removes nothing.

`make prune` keeps the settings of the apps it uninstalls. When you press `y`, Homebrew also stops trusting every tap, formula, and cask that the config does not declare. Only formulae and casks that the config lists by full name, such as `tangled/tap/tangled`, stay trusted.

### Dotfiles

The playbook clones the dotfiles to `~/dotfiles` and links each file that `config/defaults/dotfiles.yml` lists. The pull stops with an error if `~/dotfiles` has uncommitted changes to tracked files or local commits that are not on the branch it pulls.

Every device pulls `main` unless its config sets `dotfiles_repo_version`. `work-macbook` pulls `cloudflare`.

### Claude Code

The dotfiles track the instruction doc and skills under `.config/agents/`. `config/defaults/agents.yml` declares the settings and plugins that symlinks cannot express. Claude Code rewrites its own `settings.json`, so `tasks/agents.yml` merges the declared keys over the existing file instead of replacing it.

### Node.js

Vite+ manages Node.js, npm, and pnpm, and replaces Corepack. `config/defaults/npm.yml` lists the global packages and sets `vite_plus_nodejs_version: latest`, which tracks the Node.js Current release. The dotfiles shell setup loads the environment and completions that Vite+ generates.

## Linux support

This branch supports macOS only. The `omarchy` branch holds an old Arch Linux and Hyprland setup that I no longer maintain.

## Credits

Thanks to [Jeff Geerling (@geerlingguy)](https://github.com/geerlingguy). His repository to set up a new macOS device for development, [`mac-dev-playbook`](https://github.com/geerlingguy/mac-dev-playbook), was a large help and a good source of information. I used it to give this project a similar structure, adapted to my own requirements.
