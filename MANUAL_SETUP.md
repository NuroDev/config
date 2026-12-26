# Manual setup

Some setup steps cannot be automated. Like Jeff Geerling's [`mac-dev-playbook/full-mac-setup.md`](https://github.com/geerlingguy/mac-dev-playbook/blob/master/full-mac-setup.md) guide, this guide covers the steps to do by hand after the playbook runs on a new macOS device.

## Password manager (personal MacBook only)

Open [1Password](https://1password.com/) and sign in to your account.

## GitHub SSH key and commit signing

The playbook generates an `ed25519` SSH key at `~/.ssh/id_ed25519` and writes `~/.ssh/allowed_signers`, which git uses to verify your own signatures locally. To finish, register the **public** key with GitHub:

```sh
# Authentication — required, since the gitconfig rewrites github.com HTTPS to SSH
gh ssh-key add ~/.ssh/id_ed25519.pub --type authentication --title "$(scutil --get ComputerName)"

# Signing — gives commits the green "Verified" badge
gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title "$(scutil --get ComputerName) signing"
```

If `gh` isn't authenticated yet, add the same key twice at <https://github.com/settings/ssh/new>, once as an _Authentication Key_ and once as a _Signing Key_.

The first playbook run skips the private assets repository because GitHub does not know the key yet. Clone it now with `make assets DEVICE=<device>`.

## Browser

- Open Dia (personal MacBook) or Google Chrome (work MacBook) and sign in to your account when it prompts you.
- Configure settings:
  - Enable the `Warn before quit` option.
  - Change the default search engine to `DuckDuckGo`.
- Sign in to the accounts you need on the websites you use often.

## Rocket (emojis, MacBooks only)

- Enable the setting to start Rocket at login.
- Add [Raycast](https://www.raycast.com/) to the list of disabled apps.
- Add `app.slack.com` to the list of disabled websites.

## Klack (personal MacBook only)

- Enable the setting to start Klack at login.
- Change the switches to `Cream`.

## Hot

- Enable the setting to start Hot at login.

## Spotify (MacBooks only)

Open [Spotify](https://www.spotify.com/) and sign in to your account.

## Discord (personal MacBook only)

Open [Discord](https://discord.com/) and sign in to your account.

## Docker

The playbook installs [Docker Desktop](https://www.docker.com/) on the work MacBook and darkstar, and [OrbStack](https://orbstack.dev/) on the personal MacBook. Open the installed one and finish its setup.

## Visual Studio Code

- Open [Visual Studio Code](https://code.visualstudio.com/) and sign in to your account.
- Enable the `Settings Sync` feature.

## Gander (Quick Look)

- Open [Gander](https://ganderfinder.com/) once so macOS registers its Quick Look extension. If the playbook could not install it, select `Get` on its [App Store page](https://apps.apple.com/gb/app/gander-quick-look-preview/id6817038818) first.
- In `System Settings > General > Login Items & Extensions > Quick Look`, check that Gander is turned on.

## Menu bar

Reorder the menu bar items to match this order, from right to left:

- Date and time
- Control Centre
- Spotlight Search
- WiFi
- Battery
- Rocket (MacBooks only)
- Cleanshot (personal MacBook only)
- 1Password (personal MacBook only)
- Klack (personal MacBook only)
- Docker (work MacBook and darkstar only)
- Hot
