#!/usr/bin/env bash
# Install extensions into VS Code profiles — updated 2026-12-01 (adds Claude Code and Vim)
#
# BEFORE you run this: create the four profiles in VS Code first
# (Flutter, JS, Python, Go). Set Settings, Keyboard Shortcuts, Snippets
# and Tasks to "Use Default profile"; leave Extensions separate.
#
# Usage:
#   bash setup-profiles.sh              # install into the four profiles
#   bash setup-profiles.sh --clean-default
#                                       # also remove language extensions from
#                                       # the Default profile (run after checking
#                                       # that the profiles work)

set -u

# ---------- Shared: installed into every profile (and kept in Default) ----------
SHARED=(
  nedy.lights-out
  vscode-icons-team.vscode-icons
  usernamehw.errorlens
  aaron-bond.better-comments
  streetsidesoftware.code-spell-checker
  davidanson.vscode-markdownlint
  redhat.vscode-yaml
  tombi-toml.tombi
  docker.docker
  github.vscode-github-actions
  matthewpi.caddyfile-support
  nefrob.vscode-just-syntax
  ms-vscode-remote.remote-ssh
  ms-vscode-remote.remote-ssh-edit
  ms-vscode.remote-explorer
  qwtel.sqlite-viewer
  pomdtr.excalidraw-editor
  anthropic.claude-code                # editor diffs for the claude CLI
  vscodevim.vim                        # Vim keys
)

# ---------- Per profile ----------
PYTHON=(
  ms-python.python
  ms-python.debugpy
  ms-python.vscode-python-envs
  charliermarsh.ruff
  astral-sh.ty
  ms-toolsai.jupyter
  ms-toolsai.jupyter-renderers
  mtxr.sqltools
  mtxr.sqltools-driver-pg
  mtxr.sqltools-driver-mysql
  mtxr.sqltools-driver-sqlite
)

FLUTTER=(
  dart-code.dart-code
  dart-code.flutter
  mathiasfrohlich.kotlin
  # vscjava.vscode-gradle              # runs a Java-based Gradle server; see the chat
)

JS=(
  dbaeumer.vscode-eslint
  esbenp.prettier-vscode
  ecmel.vscode-html-css
  pranaygp.vscode-css-peek
  kisstkondoros.vscode-gutter-preview
)

GO=(
  golang.go
)

install_into() {
  local profile="$1"; shift
  local flag=()
  [[ "$profile" != "Default" ]] && flag=(--profile "$profile")
  echo "=== $profile ==="
  for ext in "$@"; do
    code "${flag[@]}" --install-extension "$ext" || echo "  FAILED: $ext"
  done
}

install_into "Default" "${SHARED[@]}"
install_into "Python"  "${SHARED[@]}" "${PYTHON[@]}"
install_into "Flutter" "${SHARED[@]}" "${FLUTTER[@]}"
install_into "JS"      "${SHARED[@]}" "${JS[@]}"
install_into "Go"      "${SHARED[@]}" "${GO[@]}"

if [[ "${1:-}" == "--clean-default" ]]; then
  echo "=== Removing language extensions from the Default profile ==="
  for ext in "${PYTHON[@]}" "${FLUTTER[@]}" "${JS[@]}" "${GO[@]}" vscjava.vscode-gradle; do
    code --uninstall-extension "$ext" || true
  done
fi

echo
echo "Check each profile with:  code --profile <Name> --list-extensions"
