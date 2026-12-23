#!/usr/bin/env bash
# SSH access for the root-run backups to druv (`make restic-druv-ssh`).
# Needs sudo, your own SSH login to druv@druv, and chezmoi-applied
# ~/.config/resticprofile (druv.env, druv-connect.sh, ssh_config).
#
# 1. Root key /root/.ssh/restic_druv (ed25519, no passphrase: the backups run
#    unattended).
# 2. On druv, that key may only run sftp-server: no shell, no port forwarding.
#    It can still read and delete any file the druv user owns over SFTP.
# 3. druv's host key from your known_hosts goes to root's known_hosts, so root
#    trusts the same key you already accepted (alias "druv" for LAN and
#    Tailscale, see ssh_config).
# 4. Test: root lists /mnt/system_backup over SFTP.
#
# Every step checks the current state first, so the script can be run again.
set -euo pipefail

KEY=/root/.ssh/restic_druv
RP_DIR="$HOME/.config/resticprofile"
SFTP_SERVER=/usr/lib/openssh/sftp-server

step() { printf '\n==> %s\n' "$*"; }
# Your own connection to druv, over the same LAN/Tailscale choice.
druv_ssh() { ssh -o ProxyCommand="$RP_DIR/druv-connect.sh" -o HostKeyAlias=druv druv@druv "$@"; }

for f in druv.env druv-connect.sh ssh_config; do
    [ -e "$RP_DIR/$f" ] || { echo "$RP_DIR/$f missing: run chezmoi apply first" >&2; exit 1; }
done

step "root SSH key $KEY"
sudo install -d -m 700 /root/.ssh
if sudo test -e "$KEY"; then
    echo "$KEY: already exists"
else
    sudo ssh-keygen -q -t ed25519 -N '' -C "restic@$(hostname)" -f "$KEY"
    echo "$KEY: created"
fi

step "authorize the key on druv (SFTP only)"
pub=$(sudo cat "$KEY.pub")
line="restrict,command=\"$SFTP_SERVER\" $pub"
# The line goes over stdin, so no quoting through the remote shell.
printf '%s\n' "$line" | druv_ssh 'read -r l
mkdir -p ~/.ssh && chmod 700 ~/.ssh && touch ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys
if grep -qxF "$l" ~/.ssh/authorized_keys; then echo "druv: already authorized"
else printf "%s\n" "$l" >> ~/.ssh/authorized_keys && echo "druv: authorized"; fi'

step "druv host key for root"
if sudo ssh-keygen -F druv -f /root/.ssh/known_hosts > /dev/null 2>&1; then
    echo "/root/.ssh/known_hosts: druv already known"
else
    entry=$(ssh-keygen -F druv -f "$HOME/.ssh/known_hosts" | grep -v '^#' || true)
    [ -n "$entry" ] || { echo "no 'druv' entry in ~/.ssh/known_hosts: run 'ssh druv@druv' once and check the fingerprint" >&2; exit 1; }
    printf '%s\n' "$entry" | sudo tee -a /root/.ssh/known_hosts > /dev/null
    echo "/root/.ssh/known_hosts: druv added"
fi

step "test: root lists /mnt/system_backup over SFTP"
echo 'ls /mnt/system_backup' | sudo sftp -b - -F "$RP_DIR/ssh_config" druv
