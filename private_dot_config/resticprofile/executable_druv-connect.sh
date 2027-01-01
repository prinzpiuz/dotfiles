#!/bin/bash
# SSH ProxyCommand for druv (see ssh_config): use the home LAN when druv
# answers there, otherwise Tailscale. Addresses come from druv.env next to
# this script, so a new home network needs only an edit of that file.
# ssh_config sets HostKeyAlias druv, so on a foreign network a device that
# happens to use the same LAN address fails the host key check instead of
# receiving the backup.
set -u
dir=$(dirname "$(readlink -f "$0")")
env_file="$dir/druv.env"

DRUV_LAN_IP=
DRUV_TAILSCALE_IP=
DRUV_SSH_PORT=22
# Parsed, not sourced: root runs this script and the file is user-writable.
[ -r "$env_file" ] || { echo "druv-connect: cannot read $env_file" >&2; exit 1; }
while IFS='=' read -r key value; do
	case "$key" in
	DRUV_LAN_IP | DRUV_TAILSCALE_IP | DRUV_SSH_PORT) printf -v "$key" '%s' "$value" ;;
	esac
done < "$env_file"

port=$DRUV_SSH_PORT
if [ -n "$DRUV_LAN_IP" ] && timeout 2 bash -c "echo > /dev/tcp/$DRUV_LAN_IP/$port" 2> /dev/null; then
	echo "druv-connect: LAN $DRUV_LAN_IP:$port" >&2
	exec socat STDIO "TCP:$DRUV_LAN_IP:$port"
fi
[ -n "$DRUV_TAILSCALE_IP" ] || { echo "druv-connect: LAN ${DRUV_LAN_IP:-(not set)} unreachable and DRUV_TAILSCALE_IP not set in $env_file" >&2; exit 1; }
echo "druv-connect: LAN ${DRUV_LAN_IP:-(not set)} unreachable, using Tailscale $DRUV_TAILSCALE_IP:$port" >&2
exec socat STDIO "TCP:$DRUV_TAILSCALE_IP:$port,connect-timeout=10"
