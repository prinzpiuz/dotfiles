#!/usr/bin/env bash
# One-time system settings after a fresh Debian install, once the packages are
# installed (`make all`, or at least `make wm system-tools`) and chezmoi has
# applied the dotfiles (`chezmoi apply`; the GRUB and login-screen steps read
# ~/wallpapers). Run it with `make post-install`.
#
# Every step checks the current state first, so the script can be run again.
# It needs sudo. Log out and back in afterwards: new group memberships and the
# new locale only reach programs started from a new login. Reboot for the
# logind change.
set -euo pipefail

HM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# System language. en_IN without .UTF-8 is ISO-8859-1: Wayland apps (fuzzel,
# FlipClock) then fail to load the keyboard compose table and dead keys stop
# working.
LOCALE="en_IN.UTF-8"

step() { printf '\n==> %s\n' "$*"; }

# Write a root-owned file only when its content differs.
write_if_changed() {
    local file=$1 text=$2
    if [ "$(cat "$file" 2>/dev/null)" = "$text" ]; then
        echo "$file: already set"
    else
        printf '%s\n' "$text" | sudo tee "$file" > /dev/null
        echo "$file: written"
    fi
}

# 1. Locale: set LANG to the UTF-8 variant in /etc/default/locale.
step "locale: LANG=$LOCALE"
# locale -a lists UTF-8 locales as "en_IN.utf8".
locale_name="${LOCALE%%.*}.utf8"
if ! locale -a | grep -qx "$locale_name"; then
    echo "locale $locale_name is not generated; run 'sudo dpkg-reconfigure locales', select $LOCALE, then run this again" >&2
    exit 1
fi
if grep -qx "LANG=\"\?$LOCALE\"\?" /etc/default/locale 2>/dev/null; then
    echo "already set"
else
    sudo update-locale LANG="$LOCALE"
    grep LANG /etc/default/locale
fi

# 2. Groups for the login user.
#    systemd-journal: read system logs with journalctl without sudo.
#    docker: use docker without sudo, and lets the i3status-rs docker block
#    read /var/run/docker.sock. This group gives root-equivalent access.
step "groups for $USER"
for group in systemd-journal docker; do
    if ! getent group "$group" > /dev/null; then
        echo "$group: group does not exist (is the package installed? docker: make docker); skipped"
    elif id -nG "$USER" | tr ' ' '\n' | grep -qx "$group"; then
        echo "$group: already a member"
    else
        sudo usermod -aG "$group" "$USER"
        echo "$group: added"
    fi
done

# 3. Lid: logind must not suspend when the lid closes. The laptop runs with the
#    lid closed on an external monitor; without this it suspends once swayidle
#    turns the monitor off. A drop-in, so /etc/systemd/logind.conf stays as
#    shipped. The sway config turns the built-in keyboard off while the lid
#    is closed.
step "logind: ignore the lid switch"
lid_conf=/etc/systemd/logind.conf.d/lid.conf
lid_text='[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore'
[ -d /etc/systemd/logind.conf.d ] || sudo install -d /etc/systemd/logind.conf.d
write_if_changed "$lid_conf" "$lid_text"
systemd-analyze cat-config systemd/logind.conf | grep '^HandleLid'

# 4. Automatic security updates (unattended-upgrades, from `make system-tools`).
#    20auto-upgrades turns on the daily apt timers: refresh package lists and
#    run unattended-upgrade. Debian's own 50unattended-upgrades also allows
#    regular stable point-release updates ("label=Debian"); the 52 file clears
#    that list (apt.conf `#clear`) and allows only Debian-Security. No automatic
#    reboot (the default); restic backups may be running.
#    Logs: /var/log/unattended-upgrades/. Test: sudo unattended-upgrade --dry-run --debug
step "unattended-upgrades: security updates only"
if ! dpkg-query -W -f='${Status}' unattended-upgrades 2>/dev/null | grep -q "install ok installed"; then
    echo "unattended-upgrades is not installed; run 'make system-tools' (or 'make unattended-upgrades') first" >&2
    exit 1
fi
auto_conf=/etc/apt/apt.conf.d/20auto-upgrades
auto_text='APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";'
sec_conf=/etc/apt/apt.conf.d/52unattended-upgrades-security-only
sec_text='// Written by hm post-install.sh: security updates only.
#clear Unattended-Upgrade::Origins-Pattern;
Unattended-Upgrade::Origins-Pattern {
        "origin=Debian,codename=${distro_codename}-security,label=Debian-Security";
        "origin=Debian,codename=${distro_codename},label=Debian-Security";
};'
write_if_changed "$auto_conf" "$auto_text"
write_if_changed "$sec_conf" "$sec_text"
apt-config dump | grep -A3 '^Unattended-Upgrade::Origins-Pattern' || echo "Unattended-Upgrade::Origins-Pattern not found in apt config" >&2
systemctl list-timers apt-daily.timer apt-daily-upgrade.timer --no-pager | head -3

# 5. Personal folders in the home folder, the same layout as the old machine.
#    projects/hobby and projects/Kodnkin: zsh makes a cd alias for every repo
#    in them. projects/work: git uses the work identity under
#    projects/work/Nuventure (~/.gitconfig includeIf). No sudo; mkdir -p leaves
#    existing folders and their contents unchanged.
step "personal folders in $HOME"
for dir in projects/hobby projects/Kodnkin projects/work Documents Media Notes; do
    if [ -d "$HOME/$dir" ]; then
        echo "~/$dir: already exists"
    else
        mkdir -p "$HOME/$dir"
        echo "~/$dir: created"
    fi
done

# 6. Settings that already have their own hm targets; each can also be run on
#    its own. They are safe to repeat.
#    tlp-setup       battery charge thresholds 75-80 % (TLP)
#    bat-setup       ~/.local/bin/bat -> /usr/bin/batcat
#    grub-background Debian wallpaper as the GRUB menu background
#    greetd-setup    nwg-hello login screen, tuigreet as fallback
#    If the login screen falls back to tuigreet, the greeter user may need the
#    video group: sudo usermod -aG video _greetd (not done here; only if needed).
step "hm settings targets"
make -C "$HM_DIR" tlp-setup bat-setup grub-background greetd-setup

step "done"
echo "Log out and back in (groups, locale). Reboot if the logind drop-in was written."
echo "Check after login: locale (LANG=$LOCALE), id (systemd-journal, docker)."
