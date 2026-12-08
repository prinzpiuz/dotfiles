
# These are custom installs handled in the Makefile directly
# - Go: golang-go from apt
# - Rust: rustup from apt (custom target in the Makefile sets the stable toolchain)
# - Node: via nvm or apt
# - Python: via apt + uv
# - Flutter/Dart: via flutter SDK

APT += python3 nodejs npm gcc make build-essential
APT += golang-go
