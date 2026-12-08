# dev/cli.mk — CLI tools and utilities

# APT packages
APT += ripgrep jq bat fzf htop fish copyq inotify-tools
# fish's conf.d/env.fish runs `vivid generate` for LS_COLORS
APT += vivid
APT += git git-extras
APT += restic ledger hledger
APT += sshfs
APT += smartmontools

# Package name overrides (apt name differs from target name)
PKG_bat := bat
PKG_fd  := fd-find

# Cargo packages
CARGO += eza zoxide fd tree-sitter-cli stylua
