#!/usr/bin/env bash
# Create the restic repository for this laptop on druv (`make restic-druv-init`).
# Run after `make restic-druv-ssh`. Needs sudo.
#
# 1. Password file: 32 random bytes (base64), root-only (600). Save the
#    password in Bitwarden afterwards (`sudo cat` the file): without it the
#    repository cannot be read, and a dead laptop takes the file with it.
# 2. Repository: format version 2 (compression). Skipped if the repository
#    already opens with this password; restic init itself also refuses to
#    overwrite an existing repository.
# 3. Check: print the repository config and the (empty) snapshot list.
set -euo pipefail

PASSWORD_FILE=/etc/resticprofile/druv-E470.password
REPO=sftp:druv:/mnt/system_backup/E470
RP_DIR="$HOME/.config/resticprofile"

step() { printf '\n==> %s\n' "$*"; }
restic_druv() {
    sudo restic -r "$REPO" --password-file "$PASSWORD_FILE" \
        -o sftp.command="ssh -F $RP_DIR/ssh_config druv -s sftp" "$@"
}

[ -e "$RP_DIR/ssh_config" ] || { echo "$RP_DIR/ssh_config missing: run chezmoi apply first" >&2; exit 1; }

step "password file $PASSWORD_FILE"
sudo install -d -m 700 /etc/resticprofile
if sudo test -s "$PASSWORD_FILE"; then
    echo "$PASSWORD_FILE: already exists"
else
    sudo sh -c "umask 077 && head -c 32 /dev/urandom | base64 > '$PASSWORD_FILE'"
    echo "$PASSWORD_FILE: created"
fi

step "repository $REPO"
if restic_druv cat config > /dev/null 2>&1; then
    echo "$REPO: already initialized"
else
    restic_druv init --repository-version 2
fi

step "check"
restic_druv cat config
restic_druv snapshots

echo
echo "Save the password in Bitwarden now: sudo cat $PASSWORD_FILE"
