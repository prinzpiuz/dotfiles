
# Sway (Wayland) stack. xwayland runs X11-only apps such as CopyQ under sway.
APT += sway swaybg swayidle swaylock xwayland kanshi wdisplays
APT += fuzzel grim slurp wl-clipboard xdg-desktop-portal-wlr
APT += qtwayland5 qt6-wayland
APT += dunst upower tlp
# Networking through nmcli/nmtui (no tray applet), brightness keys, the polkit
# password prompt (started from the sway config), secret storage, GTK file
# dialogs and GTK settings under sway.
APT += network-manager brightnessctl lxpolkit gnome-keyring xdg-desktop-portal-gtk dconf-cli
APT += greetd tuigreet
APT += papirus-icon-theme arc-theme

# i3status-rust works with swaybar unchanged; it is a cargo package (not in
# Debian 13). Its boring-sys dependency runs bindgen, which needs libclang.
CARGO += i3status-rs
APT += libclang-dev
i3status-rs: libclang-dev
