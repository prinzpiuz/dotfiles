# Laptop power management, system info and bat. tlp is configured by the
# tlp-setup target in makefile; bat-setup links Debian's batcat as bat.
APT += tlp fastfetch bat
# Automatic security updates; configured by post-install.sh (security only)
APT += unattended-upgrades
# Copying data between machines (migration: see the wiki)
APT += rsync
