# dev/cli.mk — CLI tools and utilities

# APT packages
APT += ripgrep jq fzf htop fish inotify-tools
# fish's conf.d/env.fish runs `vivid generate` for LS_COLORS
APT += vivid
APT += git git-extras
APT += restic ledger hledger
# socat: ~/.config/resticprofile/druv-connect.sh relays the SSH connection to druv
APT += socat
# notify-send: ~/.config/resticprofile/notify-fail.sh shows failed backups
APT += libnotify-bin
APT += sshfs
APT += smartmontools

# Package name overrides (apt name differs from target name)
PKG_fd  := fd-find

# Cargo packages
CARGO += eza zoxide fd tree-sitter-cli stylua
