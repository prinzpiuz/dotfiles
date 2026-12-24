#!/bin/sh
# resticprofile run-after-fail: show a desktop notification (dunst) when a
# backup, forget, prune or check fails. resticprofile runs it as root with
# PROFILE_NAME, PROFILE_COMMAND and ERROR_MESSAGE set; the notification goes
# to the session bus of the user who owns this file. The full output is in
# the journal (scheduled runs) or the terminal.
user=$(stat -c %U "$0")
uid=$(id -u "$user")
bus=/run/user/$uid/bus
summary="Backup failed: ${PROFILE_NAME:-?} ${PROFILE_COMMAND:-?}"
echo "notify-fail: $summary: ${ERROR_MESSAGE:-}" >&2
# Not logged in: no session bus, so the journal line above is all there is.
[ -S "$bus" ] || exit 0
runuser -u "$user" -- env DBUS_SESSION_BUS_ADDRESS="unix:path=$bus" \
	notify-send -u critical -a resticprofile "$summary" \
	"${ERROR_MESSAGE:-see journalctl -u 'resticprofile-*'}"
