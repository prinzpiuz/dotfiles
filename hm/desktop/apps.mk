
APT += kdenlive swayimg vlc
APT += ibus python3-levenshtein
APT += bluez
# Terminal Bluetooth manager (pair, trust, connect); built against D-Bus
APT += pkg-config
CARGO += bluetui
bluetui: libdbus-1-dev pkg-config
# WireGuard VPNs run through NetworkManager; wg shows tunnel state
APT += wireguard-tools

# Package name overrides

# Firefox, Google Chrome, Obsidian — installed via .deb or custom scripts
# See custom targets in Makefile
