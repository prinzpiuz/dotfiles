# =============================================================================
# System Setup Makefile
# Declares every tool on the system, grouped by purpose.
# Inspired by: https://thottingal.in/blog/2026/03/29/home-maker/
#
# Usage:
#   make all          - Install everything
#   make dev          - Install dev tools only
#   make desktop      - Install desktop apps only
#   make <package>    - Install a single package
#   ./hm.sh           - Interactive fuzzy installer
# =============================================================================

# Include all module files
include dev/cli.mk
include dev/python.mk
include dev/node.mk
include dev/go.mk
include dev/rust.mk
include dev/languages.mk
include desktop/apps.mk
include desktop/wm.mk
include desktop/audio.mk
include desktop/fonts.mk
include desktop/system.mk

# =============================================================================
# Package manager commands
# =============================================================================
APT_INSTALL   := sudo apt-get install -y
CARGO_INSTALL := cargo install
UV_INSTALL    := uv tool install
GO_INSTALL    := go install
NPM_INSTALL   := sudo npm i -g
PIP_INSTALL   := pip install --break-system-packages

# =============================================================================
# Helper functions
# =============================================================================
# Split name@version
pkg-name    = $(firstword $(subst @, ,$(1)))
pkg-version = $(word 2,$(subst @, ,$(1)))
# Resolve PKG_ overrides (e.g., PKG_fd := fd-find)
pkg-pkgname = $(or $(PKG_$(call pkg-name,$(1))),$(call pkg-name,$(1)))

# =============================================================================
# Target generators — one per package manager
# =============================================================================
define gen-apt
.PHONY: $(call pkg-name,$(1))
$(call pkg-name,$(1)):
	@echo "installing/upgrading $$@..."
	@$(APT_INSTALL) $(call pkg-pkgname,$(1))
endef

define gen-cargo
.PHONY: $(call pkg-name,$(1))
$(call pkg-name,$(1)):
	@echo "installing/upgrading $$@..."
	@$(CARGO_INSTALL) $(call pkg-pkgname,$(1))
endef

define gen-uv
.PHONY: $(call pkg-name,$(1))
$(call pkg-name,$(1)):
	@echo "installing/upgrading $$@..."
	@$(UV_INSTALL) $(call pkg-pkgname,$(1))
endef

define gen-go
.PHONY: $(call pkg-name,$(1))
$(call pkg-name,$(1)):
	@echo "installing/upgrading $$@..."
	@$(GO_INSTALL) $(call pkg-pkgname,$(1))@latest
endef

define gen-npm
.PHONY: $(call pkg-name,$(1))
$(call pkg-name,$(1)):
	@echo "installing/upgrading $$@..."
	@$(NPM_INSTALL) $(call pkg-pkgname,$(1))
endef

define gen-pip
.PHONY: $(call pkg-name,$(1))
$(call pkg-name,$(1)):
	@echo "installing/upgrading $$@..."
	@$(PIP_INSTALL) $(call pkg-pkgname,$(1))
endef

# =============================================================================
# Expand lists into targets
# =============================================================================
$(foreach p,$(APT),$(eval $(call gen-apt,$(p))))
$(foreach p,$(CARGO),$(eval $(call gen-cargo,$(p))))
$(foreach p,$(UV),$(eval $(call gen-uv,$(p))))
$(foreach p,$(GO),$(eval $(call gen-go,$(p))))
$(foreach p,$(NPM),$(eval $(call gen-npm,$(p))))
$(foreach p,$(PIP),$(eval $(call gen-pip,$(p))))

# =============================================================================
# Custom installs — tools not in any package manager
# =============================================================================
# The installer defaults to ./bin (relative to the current dir), so pin it to
# ~/.local/bin and call it by full path: that dir may not be on PATH yet.
CHEZMOI := $(HOME)/.local/bin/chezmoi

.PHONY: chezmoi
chezmoi:
	@echo "installing/upgrading $@..."
	@sh -c "$$(curl -fsLS get.chezmoi.io)" -- -b "$(dir $(CHEZMOI))"

.PHONY: neovim
neovim:
	@echo "installing/upgrading $@..."
	@curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
	@sudo rm -rf /opt/nvim-linux-x86_64
	@sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
	@sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
	@rm -f nvim-linux-x86_64.tar.gz

.PHONY: kitty
kitty:
	@echo "installing/upgrading $@..."
	@curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin
	@sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator $(HOME)/.local/kitty.app/bin/kitty 100
	@# The fish abbrs and git difftool call `kitty` by name, so it must be on PATH.
	@mkdir -p $(HOME)/.local/bin $(HOME)/.local/share/applications
	@ln -sf $(HOME)/.local/kitty.app/bin/kitty $(HOME)/.local/kitty.app/bin/kitten $(HOME)/.local/bin/
	@# Desktop entries so fuzzel lists kitty, pointed at the install in ~/.local.
	@cp $(HOME)/.local/kitty.app/share/applications/kitty.desktop $(HOME)/.local/kitty.app/share/applications/kitty-open.desktop $(HOME)/.local/share/applications/
	@sed -i "s|Icon=kitty|Icon=$(HOME)/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g; s|Exec=kitty|Exec=$(HOME)/.local/kitty.app/bin/kitty|g" \
		$(HOME)/.local/share/applications/kitty.desktop $(HOME)/.local/share/applications/kitty-open.desktop
	@echo ""
	@echo "kitty installed in $(HOME)/.local/kitty.app, linked into ~/.local/bin, desktop entries added. Next steps:"
	@echo "  1. Install the font kitty.conf uses (FiraCode Nerd Font): make nerd-fonts"
	@echo "     Check: kitty +list-fonts | grep 'FiraCode Nerd Font'"
	@echo "  2. Apply the config from chezmoi (~/.config/kitty): chezmoi apply -v ~/.config/kitty"
	@echo "  3. Reload sway (Mod+Shift+c), then open kitty with Mod+Return."

.PHONY: uv
uv:
	@echo "installing/upgrading $@..."
	@curl -LsSf https://astral.sh/uv/install.sh | sh

# The installer offers to delete an existing install and reads the answer
# from the tty, so a re-run aborts; upgrade with `omf update` instead.
# Running it as /dev/stdin gives it a script path (its `status -f` calls
# otherwise fail with readlink/dirname errors).
OMF_PATH := $(HOME)/.local/share/omf

.PHONY: oh-my-fish
oh-my-fish:
	@echo "installing/upgrading $@..."
	@if test -d "$(OMF_PATH)"; then \
		fish -c 'omf update'; \
	else \
		curl -fsSL https://raw.githubusercontent.com/oh-my-fish/oh-my-fish/master/bin/install | fish /dev/stdin --noninteractive; \
	fi

.PHONY: fisher
fisher:
	@echo "installing/upgrading $@..."
	@fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"

.PHONY: fish-plugins
fish-plugins: fisher
	@echo "installing fish plugins..."
	@fish -c "fisher install patrickf1/fzf.fish"
	@fish -c "fisher install meaningful-ooo/sponge"
	@fish -c "fisher install franciscolourenco/done"
	@fish -c "fisher install ilancosman/tide@v6"
	@# Reproduces the tide prompt that used to live in a chezmoi-managed
	@# fish_variables (all 159 tide_* values match).
	@fish -c "tide configure --auto --style=Lean --prompt_colors='True color' --show_time=No --lean_prompt_height='Two lines' --prompt_connection=Dotted --prompt_connection_andor_frame_color=Darkest --prompt_spacing=Sparse --icons='Few icons' --transient=No"

# Homebrew's installer asks for build-essential (compilers for bottles built
# from source). PATH is set by ~/.config/fish/conf.d/brew.fish, so the
# installer's ~/.bashrc instructions are not needed for fish.
.PHONY: homebrew
homebrew: build-essential
	@echo "installing/upgrading $@..."
	@/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

.PHONY: tailscale
tailscale:
	@echo "installing/upgrading $@..."
	@curl -fsSL https://tailscale.com/install.sh | sh

# Official GitHub apt repo. Debian's own gh package is outdated, and gh's docs
# say its 2.45/2.46 builds are broken: https://github.com/cli/cli/blob/trunk/docs/install_linux.md
.PHONY: gh
gh:
	@echo "installing/upgrading $@..."
	@sudo mkdir -p -m 755 /etc/apt/keyrings /etc/apt/sources.list.d
	@out=$$(mktemp) && curl -fsSL -o $$out https://cli.github.com/packages/githubcli-archive-keyring.gpg \
		&& sudo install -m 644 $$out /etc/apt/keyrings/githubcli-archive-keyring.gpg && rm -f $$out
	@echo "deb [arch=$$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
		| sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
	@sudo apt update
	@sudo apt install -y gh

# Debian 13 ships the tldr client as tealdeer; it starts with an empty page
# cache, so download the pages right after installing.
# Debian's rustup provides /usr/bin/cargo and rustc as rustup proxies, but
# installs no toolchain; cargo targets fail until a default is set.
.PHONY: rustup
rustup:
	@echo "installing/upgrading $@..."
	@$(APT_INSTALL) rustup
	@rustup default stable
	@rustup update stable

# Yazi's docs say it must be installed through yazi-build (which installs
# yazi-fm and yazi-cli); plain `cargo install yazi-fm` is not supported.
.PHONY: yazi
yazi:
	@echo "installing/upgrading $@..."
	@$(CARGO_INSTALL) --force yazi-build

# Polkit agent (GTK4). Not in Debian, and the crates.io crate named soteria is
# an unrelated project, so build from the upstream repo at a pinned tag.
SOTERIA_VERSION := v0.3.2

.PHONY: soteria
soteria: libgtk-4-dev libpolkit-agent-1-dev
	@echo "installing/upgrading $@..."
	@$(CARGO_INSTALL) --locked --git https://github.com/imvaskel/soteria --tag $(SOTERIA_VERSION) soteria

# Mozilla's own APT repo: Debian 13 ships only firefox-esr. The pin makes apt
# prefer Mozilla's packages over Debian's.
MOZILLA_KEY := /etc/apt/keyrings/packages.mozilla.org.asc
MOZILLA_FPR := 35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3

.PHONY: firefox
firefox:
	@echo "installing/upgrading $@..."
	@sudo install -d -m 0755 /etc/apt/keyrings
	@curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg | sudo tee $(MOZILLA_KEY) > /dev/null
	@gpg -n -q --import --import-options import-show $(MOZILLA_KEY) | grep -q $(MOZILLA_FPR) \
		|| { echo "Mozilla key fingerprint is not $(MOZILLA_FPR); not adding the repo"; exit 1; }
	@echo "deb [signed-by=$(MOZILLA_KEY)] https://packages.mozilla.org/apt mozilla main" \
		| sudo tee /etc/apt/sources.list.d/mozilla.list > /dev/null
	@printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' \
		| sudo tee /etc/apt/preferences.d/mozilla > /dev/null
	@sudo apt-get update
	@$(APT_INSTALL) firefox

# Google's signed apt repo, written with the same keyring path and .sources
# file that Chrome's own maintainer script creates (it rewrites them on
# install and keeps them through a cron job), so the two never disagree.
GOOGLE_KEY := /usr/share/keyrings/google-chrome.gpg
GOOGLE_FPR := EB4C1BFD4F042F6DDDCCEC917721F63BD38B4796

.PHONY: google-chrome
google-chrome:
	@echo "installing/upgrading $@..."
	@sudo install -d -m 0755 /usr/share/keyrings
	@curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor | sudo tee $(GOOGLE_KEY) > /dev/null
	@gpg -n -q --import --import-options import-show $(GOOGLE_KEY) | grep -q $(GOOGLE_FPR) \
		|| { echo "Google key fingerprint is not $(GOOGLE_FPR); not adding the repo"; exit 1; }
	@printf 'Types: deb\nURIs: https://dl.google.com/linux/chrome-stable/deb/\nSuites: stable\nComponents: main\nArchitectures: amd64\nSigned-By: $(GOOGLE_KEY)\n' \
		| sudo tee /etc/apt/sources.list.d/google-chrome.sources > /dev/null
	@sudo apt-get update
	@$(APT_INSTALL) google-chrome-stable

# Docker's apt repo, as in https://docs.docker.com/engine/install/debian/.
# Debian's docker.io lags behind and has no compose/buildx plugins.
DOCKER_KEY := /etc/apt/keyrings/docker.asc
DOCKER_FPR := 9DC858229FC7DD38854AE2D88D81803C0EBFCD88

.PHONY: docker
docker:
	@echo "installing/upgrading $@..."
	@sudo install -d -m 0755 /etc/apt/keyrings
	@curl -fsSL https://download.docker.com/linux/debian/gpg | sudo tee $(DOCKER_KEY) > /dev/null
	@gpg -n -q --import --import-options import-show $(DOCKER_KEY) | grep -q $(DOCKER_FPR) \
		|| { echo "Docker key fingerprint is not $(DOCKER_FPR); not adding the repo"; exit 1; }
	@printf 'Types: deb\nURIs: https://download.docker.com/linux/debian\nSuites: %s\nComponents: stable\nArchitectures: %s\nSigned-By: $(DOCKER_KEY)\n' \
		"$$(. /etc/os-release && echo $$VERSION_CODENAME)" "$$(dpkg --print-architecture)" \
		| sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null
	@sudo apt-get update
	@$(APT_INSTALL) docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
	@systemctl is-active docker
	@echo ""
	@echo "Docker installed. 'docker' needs sudo until you join the docker group."
	@echo "The docker group gives root-equivalent access. To join it (also needed by"
	@echo "the i3status-rs docker block):"
	@echo "  sudo usermod -aG docker $(USER)   then log out and back in"
	@echo "  Check: docker run --rm hello-world"

# Microsoft's apt repo, as in https://code.visualstudio.com/docs/setup/linux.
# The preseed stops code's postinst from adding a second copy of the repo.
# Settings, keybindings, profile script and setup guide come from chezmoi
# (~/.config/Code/User).
MS_KEY := /usr/share/keyrings/microsoft.gpg
MS_FPR := BC528686B50D79E339D3721CEB3E94ADBE1229CF
VSCODE_USER := $(HOME)/.config/Code/User

.PHONY: vscode
vscode:
	@echo "installing/upgrading $@..."
	@sudo install -d -m 0755 /usr/share/keyrings
	@curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor | sudo tee $(MS_KEY) > /dev/null
	@gpg -n -q --import --import-options import-show $(MS_KEY) | grep -q $(MS_FPR) \
		|| { echo "Microsoft key fingerprint is not $(MS_FPR); not adding the repo"; exit 1; }
	@printf 'Types: deb\nURIs: https://packages.microsoft.com/repos/code\nSuites: stable\nComponents: main\nArchitectures: amd64,arm64,armhf\nSigned-By: $(MS_KEY)\n' \
		| sudo tee /etc/apt/sources.list.d/vscode.sources > /dev/null
	@echo "code code/add-microsoft-repo boolean false" | sudo debconf-set-selections
	@sudo apt-get update
	@$(APT_INSTALL) code
	@echo ""
	@echo "VS Code installed. Next steps (details: $(VSCODE_USER)/utils/vscode-setup.md, section 10.2):"
	@echo "  1. Apply the config from chezmoi: chezmoi apply -v ~/.config/Code ~/.config/fish/functions/code.fish"
	@echo "  2. Open VS Code once, then close it."
	@echo "  3. Create the profiles Flutter, JS, Python, Go (Profiles: New Profile, Copy from: None,"
	@echo "     Settings, Keyboard Shortcuts, Snippets and Tasks set to 'Use Default profile')."
	@echo "  4. Install the extensions: bash $(VSCODE_USER)/utils/setup-profiles.sh"
	@echo "     Check: code --profile Python --list-extensions"

.PHONY: tldr
tldr:
	@echo "installing/upgrading $@..."
	@$(APT_INSTALL) tealdeer
	@tldr --update

# Manual installs — no scriptable installer; these print where to get the tool
.PHONY: obsidian
obsidian:
	@echo "installing/upgrading $@..."
	@echo "Download the .deb from https://obsidian.md/ and install with: sudo dpkg -i <file>.deb"

# adw-gtk3: the libadwaita look for GTK3 apps and GTK3 file dialogs (the
# portal file chooser). Not in Debian 13; the release tarball is pinned with
# its SHA-256 and unpacked to ~/.local/share/themes (adw-gtk3, adw-gtk3-dark).
# Colours are overridden in ~/.config/gtk-3.0/gtk.css (chezmoi).
ADW_GTK3_VERSION := v6.5
ADW_GTK3_SHA256  := a81780fadfc432be0fc3d89c4ebb41aa28e4f032d42c36f9789c57dd10cfa41c
.PHONY: adw-gtk3
adw-gtk3:
	@echo "installing/upgrading $@ $(ADW_GTK3_VERSION)..."
	@mkdir -p $(HOME)/.local/share/themes
	@out=$$(mktemp) \
		&& curl -fsSL -o $$out https://github.com/lassekongo83/adw-gtk3/releases/download/$(ADW_GTK3_VERSION)/adw-gtk3$(ADW_GTK3_VERSION).tar.xz \
		&& echo "$(ADW_GTK3_SHA256)  $$out" | sha256sum -c --quiet \
		&& tar -xJf $$out -C $(HOME)/.local/share/themes \
		|| { echo "adw-gtk3 $(ADW_GTK3_VERSION): download or checksum failed ($$out)"; exit 1; }
	@ls -d $(HOME)/.local/share/themes/adw-gtk3-dark

.PHONY: ibus-uniemoji
ibus-uniemoji:
	@echo "installing/upgrading $@..."
	@echo "Install from https://github.com/salty-horse/ibus-uniemoji (needs python3-levenshtein, fonts-noto-color-emoji)"

.PHONY: varnam
varnam:
	@echo "installing/upgrading $@..."
	@echo "Install ibus-varnam from https://varnamproject.github.io/"

.PHONY: gogh
gogh:
	@echo "installing/upgrading $@..."
	@echo "Install from https://github.com/Gogh-Co/Gogh"

.PHONY: paisa
paisa:
	@echo "installing/upgrading $@..."
	@echo "Install from https://paisa.fyi/"

.PHONY: nerd-fonts
nerd-fonts: wget unzip
	@echo "installing FiraCode Nerd Font..."
	@mkdir -p ~/.local/share/fonts
	@cd ~/.local/share/fonts && \
		wget -q https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip && \
		unzip -o FiraCode.zip && \
		rm FiraCode.zip
	@fc-cache -fv

# Debian's fonts-font-awesome is really Font Awesome 4.7; the sway bar and
# i3status-rust (icons = "awesome6") need version 6. Pinned to the last 6.x.
# The zip is streamed into Python so no temp file is left behind.
FA6_VERSION := 6.7.2

.PHONY: font-awesome-6
font-awesome-6:
	@echo "installing Font Awesome $(FA6_VERSION)..."
	@mkdir -p ~/.local/share/fonts
	@curl -fsSL https://github.com/FortAwesome/Font-Awesome/releases/download/$(FA6_VERSION)/fontawesome-free-$(FA6_VERSION)-desktop.zip \
		| python3 -c 'import io, pathlib, sys, zipfile; z = zipfile.ZipFile(io.BytesIO(sys.stdin.buffer.read())); fs = [n for n in z.namelist() if "/otfs/" in n and n.endswith(".otf")]; fs or sys.exit("no .otf files in Font Awesome zip"); [pathlib.Path(sys.argv[1], pathlib.PurePath(n).name).write_bytes(z.read(n)) for n in fs]' ~/.local/share/fonts
	@fc-cache -f
	@fc-list | grep 'Font Awesome 6'

# Bitwarden's standalone `bw` binary (no Node.js needed). Pinned with the
# release's SHA-256; bump both together from the cli-v* release on GitHub.
# The zip is streamed into Python, which checks the hash and writes bw.
BW_VERSION := 2026.11.1
BW_SHA256  := 4c074b8d7a4365075d6628a224f65f29e6797d806b0896850973997464346622
BW_DIR     := $(HOME)/.local/bin

.PHONY: bitwarden-cli
bitwarden-cli:
	@echo "installing/upgrading $@..."
	@mkdir -p $(BW_DIR)
	@curl -fsSL https://github.com/bitwarden/clients/releases/download/cli-v$(BW_VERSION)/bw-bit-linux-$(BW_VERSION).zip \
		| python3 -c 'import hashlib, io, os, sys, zipfile; d = sys.stdin.buffer.read(); h = hashlib.sha256(d).hexdigest(); h == sys.argv[2] or sys.exit(f"bw zip sha256 {h} != expected {sys.argv[2]}"); p = os.path.join(sys.argv[1], "bw"); open(p, "wb").write(zipfile.ZipFile(io.BytesIO(d)).read("bw")); os.chmod(p, 0o755)' $(BW_DIR) $(BW_SHA256)
	@$(BW_DIR)/bw --version

.PHONY: ssh-manager
ssh-manager:
	@echo "installing/upgrading $@..."
	@$(GO_INSTALL) github.com/omegion/ssh-manager@latest

# Installed to /usr/local/bin because the backups run as root (systemd
# units), and root's PATH does not include ~/.local/bin. Without -b the
# installer writes ./bin in the current folder. It checks the release
# checksum itself.
.PHONY: resticprofile
resticprofile:
	@echo "installing/upgrading $@..."
	@curl -sfL https://raw.githubusercontent.com/creativeprojects/resticprofile/master/install.sh | sudo sh -s -- -b /usr/local/bin
	@/usr/local/bin/resticprofile version

# Battery care for the ThinkPad: stop charging at 80% and resume below 75%,
# which suits a laptop that mostly runs on AC with the lid closed. TLP's
# other defaults (CPU, PCIe, USB power saving) stay as shipped.
# `tlp fullcharge` charges to 100% once, e.g. before travelling.
# Debian installs bat as /usr/bin/batcat (the name bat is taken by another
# package). The fish cat alias and the fzf previews call `bat`.
.PHONY: bat-setup
bat-setup: bat
	@mkdir -p $(HOME)/.local/bin
	@ln -sf /usr/bin/batcat $(HOME)/.local/bin/bat
	@echo "linked ~/.local/bin/bat -> /usr/bin/batcat"

.PHONY: tlp-setup
# TLP's _BAT0 qualifier means "main battery", whatever its name in
# /sys/class/power_supply (BAT0, BAT1, BATT...), so it is not detected here;
# see /etc/tlp.conf, "Battery Care". The check only stops on machines
# without a battery.
tlp-setup: tlp
	@grep -lx Battery /sys/class/power_supply/*/type > /dev/null 2>&1 \
		|| { echo "no battery found in /sys/class/power_supply; charge thresholds not set"; exit 1; }
	@echo "configuring TLP charge thresholds..."
	@printf '# Written by hm (make tlp-setup)\nSTART_CHARGE_THRESH_BAT0=75\nSTOP_CHARGE_THRESH_BAT0=80\n' \
		| sudo tee /etc/tlp.d/01-battery-care.conf > /dev/null
	@sudo systemctl enable --now tlp.service
	@sudo tlp start
	@sudo tlp-stat -b | grep -E 'Plugin|Supported features|charge_control_(start|end)_threshold'

# GRUB menu background. The image is copied into /boot/grub so GRUB does not
# depend on the home folder; Debian's update-grub reads every
# /etc/default/grub.d/*.cfg, so /etc/default/grub itself stays as shipped.
# GRUB stretches the 1920x1080 image to the screen.
GRUB_BG_SRC := $(HOME)/wallpapers/debian_logo4k.png
GRUB_BG     := /boot/grub/debian_logo4k.png

.PHONY: grub-background
grub-background:
	@test -f $(GRUB_BG_SRC) || { echo "$(GRUB_BG_SRC) not found: run 'chezmoi apply' first"; exit 1; }
	@sudo install -m 644 $(GRUB_BG_SRC) $(GRUB_BG)
	@sudo install -d /etc/default/grub.d
	@printf '# Written by hm (make grub-background)\nGRUB_BACKGROUND="$(GRUB_BG)"\n' \
		| sudo tee /etc/default/grub.d/background.cfg > /dev/null
	@sudo update-grub
	@sudo grep -n 'background_image' /boot/grub/grub.cfg

# Login screen: nwg-hello (graphical, Debian wallpaper, native resolution on
# each screen) under a minimal sway session, with tuigreet as the fallback when
# that fails. The launcher, sway config and CSS live in greetd/ next to this
# makefile. Edits only the command line of Debian's packaged greetd config,
# keeping its vt and greeter user as shipped.
GREETD_FILES := $(CURDIR)/greetd

.PHONY: greetd-setup
greetd-setup: greetd tuigreet nwg-hello sway
	@echo "configuring greetd: nwg-hello under sway, tuigreet as fallback..."
	@test -f $(GRUB_BG_SRC) || { echo "$(GRUB_BG_SRC) not found: run 'chezmoi apply' first"; exit 1; }
	@sudo install -m 755 $(GREETD_FILES)/greetd-greeter /usr/local/bin/greetd-greeter
	@sudo install -m 644 $(GREETD_FILES)/nwg-hello-sway.conf /etc/greetd/nwg-hello-sway.conf
	@sudo install -m 644 $(GREETD_FILES)/nwg-hello.css /etc/nwg-hello/nwg-hello.css
	@sudo install -m 644 $(GREETD_FILES)/nwg-hello.json /etc/nwg-hello/nwg-hello.json
	@sudo install -m 644 $(GREETD_FILES)/nwg-hello-template.glade /etc/nwg-hello/nwg-hello-template.glade
	@sudo install -m 644 $(GREETD_FILES)/en_US /etc/nwg-hello/en_US
	@sudo install -m 644 $(GRUB_BG_SRC) /etc/nwg-hello/debian_logo4k.png
	@sudo sed -i 's|^command = .*|command = "/usr/local/bin/greetd-greeter"|' /etc/greetd/config.toml
	@grep -n '^command' /etc/greetd/config.toml
	@sudo systemctl enable greetd
	@echo "Takes effect at the next login screen (log out, or reboot)."
	@echo "If the graphical login fails, tuigreet appears instead; see why with:"
	@echo "  sudo journalctl -b -u greetd | grep greetd-greeter"

.PHONY: dotfiles
dotfiles: chezmoi
	@echo "initializing dotfiles..."
	@$(CHEZMOI) init --apply --ssh --branch linux/debian13 prinzpiuz

# =============================================================================
# Group targets
# =============================================================================
# Compilers and runtimes other groups build with: cargo needs a C toolchain,
# the node group needs npm.
.PHONY: languages
languages: build-essential gcc make python3 nodejs npm

.PHONY: cli
cli: ripgrep jq fzf htop fd fish tree-sitter-cli tldr git git-extras inotify-tools smartmontools gh

.PHONY: python
python: uv ruff ipython

.PHONY: node
node: prettier typescript

.PHONY: go-tools
go-tools: golang-go goimports ssh-manager

.PHONY: rust-tools
rust-tools: rustup stylua eza zoxide yazi

.PHONY: shell
shell: fish vivid homebrew oh-my-fish fisher fish-plugins

.PHONY: fonts
fonts: nerd-fonts font-awesome-6 fonts-inter-variable fonts-jetbrains-mono fonts-firacode fonts-noto-color-emoji fonts-powerline

.PHONY: wm
wm: sway swaybg swayidle swaylock flipclock xwayland kanshi wdisplays fuzzel grim slurp wl-clipboard cliphist libgdk-pixbuf2.0-bin xdg-desktop-portal-wlr qtwayland5 qt6-wayland qt5ct libclang-dev i3status-rs dunst upower network-manager brightnessctl gnome-keyring libpam-gnome-keyring xdg-desktop-portal-gtk soteria papirus-icon-theme libglib2.0-bin adw-gtk3 greetd-setup

.PHONY: audio
audio: pipewire-audio wireplumber pipewire-bin easyeffects
	@systemctl --user is-active pipewire.service pipewire-pulse.service wireplumber.service || { \
		echo "PipeWire is not running in this login session. Run:"; \
		echo "  systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service"; \
		echo "then 'make audio' again (or log out and back in)."; \
		exit 1; }

.PHONY: desktop-apps
desktop-apps: kitty gogh firefox google-chrome obsidian swayimg vlc bluez bluetui

.PHONY: security
security: tailscale bitwarden-cli

.PHONY: backup
backup: restic resticprofile socat libnotify-bin

.PHONY: finance
finance: ledger hledger paisa

.PHONY: editors
editors: neovim vscode

.PHONY: vpn
vpn: wireguard-tools tailscale

.PHONY: system-tools
system-tools: tlp-setup fastfetch bat-setup grub-background docker unattended-upgrades rsync

.PHONY: input-method
input-method: ibus ibus-uniemoji python3-levenshtein varnam

# =============================================================================
# Meta targets
# =============================================================================
.PHONY: dev
dev: languages rust-tools cli python node go-tools editors shell

.PHONY: desktop
desktop: wm audio desktop-apps fonts input-method security system-tools

.PHONY: all
all: dev desktop backup finance dotfiles

# =============================================================================
# Maintenance
# =============================================================================
.PHONY: clean
clean:
	@echo "cleaning package manager caches..."
	@cargo cache -a 2>/dev/null || true
	@sudo apt-get clean && sudo apt-get autoremove -y
	@uv cache clean 2>/dev/null || true
	@npm cache clean --force 2>/dev/null || true
	@go clean -cache 2>/dev/null || true

.PHONY: post-install
post-install:
	@bash $(CURDIR)/post-install.sh

.PHONY: restic-druv-ssh
restic-druv-ssh:
	@bash $(CURDIR)/restic-druv-ssh.sh

.PHONY: restic-druv-init
restic-druv-init:
	@bash $(CURDIR)/restic-druv-init.sh

.PHONY: update
update:
	@echo "updating package lists..."
	@sudo apt-get update
	@echo "done. Run 'make all' to upgrade everything."

.PHONY: help
help:
	@echo "Usage:"
	@echo "  make all           Install everything"
	@echo "  make dev           Install dev tools"
	@echo "  make desktop       Install desktop apps"
	@echo "  make languages     Install compilers and runtimes (build-essential, nodejs, npm)"
	@echo "  make cli           Install CLI tools"
	@echo "  make python        Install Python tools"
	@echo "  make shell         Install fish + plugins"
	@echo "  make fonts         Install fonts"
	@echo "  make wm            Install window manager stack"
	@echo "  make audio         Install PipeWire audio stack and Easy Effects"
	@echo "  make system-tools  Install TLP (battery care), fastfetch, bat, GRUB background, Docker, unattended-upgrades"
	@echo "  make editors       Install Neovim and VS Code"
	@echo "  make backup        Install backup tools"
	@echo "  make security      Install security tools"
	@echo "  make dotfiles      Initialize dotfiles with chezmoi"
	@echo "  make clean         Clean all package manager caches"
	@echo "  make post-install  One-time system settings after a fresh install (post-install.sh)"
	@echo "  make restic-druv-ssh  Root SSH key for the backups to druv (restic-druv-ssh.sh)"
	@echo "  make restic-druv-init Create this laptop's restic repository on druv (restic-druv-init.sh)"
	@echo "  make update        Update apt package lists"
	@echo "  make <package>     Install a single package"
	@echo "  ./hm.sh            Interactive fuzzy installer"
