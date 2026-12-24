# Using hm

`~/hm` is a Makefile that installs tools. It does not configure them; configuration is handled by chezmoi.

All commands run from `~/hm` (or use `make -C ~/hm <target>` from anywhere).

## Quick reference

| Command | What it does |
|---------|--------------|
| `make help` | List group targets |
| `make <package>` | Install or upgrade one tool, e.g. `make ripgrep` |
| `make <group>` | Install a group, e.g. `make cli` |
| `make dev` | languages, rust-tools, cli, python, node, go-tools, editors, shell |
| `make desktop` | wm, audio, desktop-apps, fonts, input-method, security, system-tools |
| `make all` | dev, desktop, backup, finance, dotfiles |
| `./hm.sh` | fzf picker over individual packages (Tab to multi-select, Enter to install, Esc to quit) |
| `make post-install` | One-time system settings after a fresh install: locale, user groups, logind lid drop-in, automatic security updates, personal folders (`~/projects/{hobby,Kodnkin,work}`, `~/Documents`, `~/Media`, `~/Notes`), then `tlp-setup bat-setup grub-background greetd-setup` (`post-install.sh`; run after `make all` and `chezmoi apply`) |
| `make restic-druv-ssh` | Root SSH key `/root/.ssh/restic_druv` for the backups to druv, allowed only to run SFTP on druv; copies druv's host key from your `~/.ssh/known_hosts` to root's; tests with an SFTP listing (`restic-druv-ssh.sh`; run after `chezmoi apply`, needs your own SSH login to druv) |
| `make restic-druv-init` | Creates the root-only password file `/etc/resticprofile/druv-E470.password` and the restic repository `sftp:druv:/mnt/system_backup/E470` (format version 2); prints its config and snapshots. Save the password in Bitwarden afterwards (`restic-druv-init.sh`; run after `make restic-druv-ssh`) |
| `make update` | `sudo apt-get update` |
| `make clean` | Clear apt, cargo, uv, npm, and go caches |
| `make -n <target>` | Dry run: print the commands without running them |

Re-running a target upgrades the tool where the package manager supports it (apt, cargo, uv, go `@latest`, npm, curl installers).

## Groups

| Group | Targets |
|-------|---------|
| `languages` | build-essential gcc make python3 nodejs npm |
| `cli` | ripgrep jq fzf htop fd fish tree-sitter-cli tldr git git-extras inotify-tools smartmontools gh |
| `python` | uv ruff ipython |
| `node` | prettier typescript |
| `go-tools` | golang-go goimports ssh-manager |
| `rust-tools` | rustup stylua eza zoxide yazi |
| `shell` | fish vivid homebrew oh-my-fish fisher fish-plugins |
| `editors` | neovim vscode |
| `fonts` | nerd-fonts font-awesome-6 fonts-inter-variable fonts-jetbrains-mono fonts-firacode fonts-noto-color-emoji fonts-powerline |
| `wm` | sway swaybg swayidle swaylock flipclock xwayland kanshi wdisplays fuzzel grim slurp wl-clipboard cliphist libgdk-pixbuf2.0-bin xdg-desktop-portal-wlr qtwayland5 qt6-wayland qt5ct libclang-dev i3status-rs dunst upower network-manager brightnessctl gnome-keyring libpam-gnome-keyring xdg-desktop-portal-gtk soteria papirus-icon-theme libglib2.0-bin adw-gtk3 greetd-setup |
| `audio` | pipewire-audio wireplumber pipewire-bin easyeffects (then checks the PipeWire user services are active) |
| `desktop-apps` | kitty gogh firefox google-chrome obsidian swayimg vlc bluez bluetui |
| `security` | tailscale bitwarden-cli |
| `backup` | restic resticprofile socat libnotify-bin |
| `finance` | ledger hledger paisa |
| `vpn` | wireguard-tools tailscale |
| `input-method` | ibus ibus-uniemoji python3-levenshtein varnam |
| `system-tools` | tlp-setup fastfetch bat-setup grub-background docker unattended-upgrades rsync |

`make dotfiles` installs chezmoi and runs `chezmoi init --apply --ssh --branch linux/debian13 prinzpiuz`. `--ssh` clones over SSH, so chezmoi's auto-push works; your SSH key must be in place first.

## Layout

```
hm/
  makefile        generators, custom install targets, groups, help
  hm.sh           fzf picker
  post-install.sh one-time system settings (make post-install)
  restic-druv-ssh.sh root SSH key for the backups to druv (make restic-druv-ssh)
  restic-druv-init.sh restic repository on druv (make restic-druv-init)
  dev/            cli.mk python.mk node.mk go.mk rust.mk languages.mk
  desktop/        apps.mk wm.mk audio.mk fonts.mk system.mk
  greetd/         login screen files installed by greetd-setup (launcher, sway config, nwg-hello CSS, settings, layout, text)
```

## Adding a package

1. Append it to the right list in the relevant `.mk` file:

   | List | Install command |
   |------|-----------------|
   | `APT` | `sudo apt-get install -y` |
   | `CARGO` | `cargo install` |
   | `UV` | `uv tool install` |
   | `GO` | `go install <pkg>@latest` |
   | `NPM` | `sudo npm i -g` |
   | `PIP` | `pip install --break-system-packages` |

   ```makefile
   APT += newtool
   ```

2. If the package manager's name differs from the target name you want to type, add an override:

   ```makefile
   CARGO += fd
   PKG_fd := fd-find      # make fd -> cargo install fd-find
   ```

   Go packages need the full module path this way:

   ```makefile
   GO += goimports
   PKG_goimports := golang.org/x/tools/cmd/goimports
   ```

3. If it needs a curl or installer script, write a target by hand in `makefile` under "Custom installs":

   ```makefile
   .PHONY: newtool
   newtool:
   	@echo "installing/upgrading $@..."
   	@curl -fsSL https://example.com/install.sh | sh
   ```

4. Optionally add it to a group target in `makefile`.

5. Check it: `make -n newtool`.

## Adding a group

1. Add the target in `makefile` under "Group targets":

   ```makefile
   .PHONY: mygroup
   mygroup: tool-a tool-b
   ```

2. Add `mygroup` to `exclude_patterns` in `hm.sh`, otherwise it shows up in the picker as a package.
3. Optionally add it to `dev`, `desktop`, or `all`, and to the `help` output.

## Other notes

- Manual targets only print where to get the tool; nothing is installed: obsidian, ibus-uniemoji, varnam, gogh, paisa.
- `make neovim` replaces `/opt/nvim-linux-x86_64` and symlinks `/usr/local/bin/nvim`.
- The whole `~/hm` directory is managed by chezmoi. Edit files through `chezmoi edit`, or run `chezmoi re-add` after editing in place; that commits and pushes to GitHub.
