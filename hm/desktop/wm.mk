
# Sway (Wayland) stack. xwayland runs X11-only apps under sway.
APT += sway swaybg swayidle swaylock xwayland kanshi wdisplays
APT += fuzzel grim slurp wl-clipboard xdg-desktop-portal-wlr
# Clipboard history (text and images); sway runs `wl-paste --watch cliphist store`.
# gdk-pixbuf-thumbnailer makes the image thumbnails in sway/clipboard.sh.
APT += cliphist libgdk-pixbuf2.0-bin
APT += qtwayland5 qt6-wayland
# Dark palette, fonts and GTK file dialogs for Qt5 apps (VLC); config in
# ~/.config/qt5ct, enabled by QT_QPA_PLATFORMTHEME=qt5ct in ~/.profile
APT += qt5ct
APT += dunst upower
# Networking through nmcli/nmtui (no tray applet), brightness keys, the polkit
# password prompt (started from the sway config), secret storage and GTK file
# dialogs.
APT += network-manager brightnessctl gnome-keyring xdg-desktop-portal-gtk
# Unlocks the login keyring with the login password; Debian's /etc/pam.d/greetd
# already calls pam_gnome_keyring.so, which this package provides.
APT += libpam-gnome-keyring
# Build dependencies of the soteria polkit agent (custom target in the Makefile)
APT += libgtk-4-dev libpolkit-agent-1-dev
APT += greetd tuigreet nwg-hello
APT += papirus-icon-theme
# gsettings: the sway config sets the GTK theme with it (native Wayland GTK
# apps read GSettings, not settings.ini)
APT += libglib2.0-bin

# i3status-rust works with swaybar unchanged; it is a cargo package (not in
# Debian 13). Its boring-sys dependency runs bindgen, which needs libclang.
APT += libclang-dev
# Its other native dependencies (TLS, D-Bus, PulseAudio client API used by
# the sound block through pipewire-pulse, lm-sensors)
APT += libssl-dev libdbus-1-dev libpulse-dev libsensors-dev
# cargo installs only the binary. The icon sets (icons = "awesome6") and
# themes are data files that upstream's install.sh copies from the crate's
# files/ folder to ~/.local/share/i3status-rust; without them the bar shows
# "Icon set 'awesome6' not found". The version is pinned so the crate source
# folder in the cargo registry has a known name.
I3RS_VERSION := 0.36.2
.PHONY: i3status-rs
i3status-rs: libclang-dev libssl-dev libdbus-1-dev libpulse-dev libsensors-dev
	@echo "installing/upgrading $@..."
	@$(CARGO_INSTALL) --locked i3status-rs --version $(I3RS_VERSION)
	@src=$$(ls -d $(HOME)/.cargo/registry/src/*/i3status-rs-$(I3RS_VERSION) | head -n 1) \
		&& test -d "$$src/files" \
		&& mkdir -p $(HOME)/.local/share/i3status-rust \
		&& cp -r "$$src"/files/* $(HOME)/.local/share/i3status-rust/ \
		|| { echo "i3status-rs $(I3RS_VERSION) source not found in ~/.cargo/registry/src"; exit 1; }
	@ls $(HOME)/.local/share/i3status-rust/icons/awesome6.toml

# FlipClock screensaver (https://github.com/AlynxZhou/flipclock), started by
# swayidle; not in Debian, so it is built from a pinned tag with meson. On
# Linux it does not quit on input itself; swayidle's resume runs pkill.
# Patch: on Linux FlipClock always calls SDL_DisableScreenSaver(), which on
# Wayland creates an idle inhibitor. sway then reports activity as soon as the
# clock starts, so swayidle runs `resume` at once (no lock on real input) and
# stops counting idle time (no later timeouts). The sed removes that one call
# (srcs/flipclock.c, the unconditional Linux one) and fails if it no longer
# matches; sway starts it with SDL_VIDEO_ALLOW_SCREENSAVER=1 so SDL does not
# add the inhibitor itself.
# Patch 2: with SDL_WINDOW_ALLOW_HIGHDPI the renderer draws in pixels, but
# FlipClock lays out the clock with SDL_GetWindowSize() (logical size). On a
# scaled output (4K at sway scale 1.5) the clock lands in the top-left two
# thirds of the screen. Without the flag SDL draws at the logical size and
# sway upscales, so the clock is centred (slightly soft). The sed replaces the
# flag with 0 in srcs/clock.c and fails if the flag is missing or remains.
# The build folder is left in /tmp. Look: ~/.config/flipclock.conf (chezmoi).
FLIPCLOCK_VERSION := v2.10.0
APT += libsdl2-dev libsdl2-ttf-dev meson ninja-build
.PHONY: flipclock
flipclock: libsdl2-dev libsdl2-ttf-dev meson ninja-build
	@echo "installing/upgrading $@ $(FLIPCLOCK_VERSION)..."
	@dir=$$(mktemp -d) \
		&& git clone -q --depth 1 --branch $(FLIPCLOCK_VERSION) https://github.com/AlynxZhou/flipclock.git "$$dir/flipclock" \
		&& cd "$$dir/flipclock" \
		&& sed -i 's|^\tSDL_DisableScreenSaver();$$|\t// hm: removed, so swayidle keeps counting idle time|' srcs/flipclock.c \
		&& grep -q 'hm: removed' srcs/flipclock.c \
		&& grep -q 'SDL_WINDOW_ALLOW_HIGHDPI' srcs/clock.c \
		&& sed -i 's|SDL_WINDOW_ALLOW_HIGHDPI|0|' srcs/clock.c \
		&& ! grep -q 'SDL_WINDOW_ALLOW_HIGHDPI' srcs/clock.c \
		&& meson setup build --prefix=/usr/local --buildtype=release --wrap-mode=nofallback \
		&& meson compile -C build \
		&& sudo meson install -C build \
		|| { echo "flipclock $(FLIPCLOCK_VERSION) build failed (sources in $$dir)"; exit 1; }
	@/usr/local/bin/flipclock -v
