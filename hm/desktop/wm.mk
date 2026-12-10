
# Sway (Wayland) stack. xwayland runs X11-only apps such as CopyQ under sway.
APT += sway swaybg swayidle swaylock xwayland kanshi wdisplays
APT += fuzzel grim slurp wl-clipboard xdg-desktop-portal-wlr
APT += qtwayland5 qt6-wayland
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
CARGO += i3status-rs
APT += libclang-dev
# Its other native dependencies (TLS, D-Bus, PulseAudio client API used by
# the sound block through pipewire-pulse, lm-sensors)
APT += libssl-dev libdbus-1-dev libpulse-dev libsensors-dev
i3status-rs: libclang-dev libssl-dev libdbus-1-dev libpulse-dev libsensors-dev
