#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/../.." && pwd)"
TPM_DIR="${HOME}/.tmux/plugins/tpm"

bootstrap_tpm() {
  if [ -d "${TPM_DIR}/.git" ]; then
    echo "[ok] TPM already exists: ${TPM_DIR}"
    return 0
  fi

  if [ -e "${TPM_DIR}" ]; then
    echo "[fail] ${TPM_DIR} exists but is not a Git checkout. Please inspect it manually." >&2
    return 1
  fi

  echo "[info] Cloning TPM into ${TPM_DIR}"
  mkdir -p "$(dirname "${TPM_DIR}")"
  git clone https://github.com/tmux-plugins/tpm "${TPM_DIR}"
}

stow_tmux() {
  echo "[info] Running Stow dry-run"
  stow --dir="${ROOT_DIR}" --target="${HOME}" --verbose --simulate tmux

  echo "[info] Linking tmux module"
  stow --dir="${ROOT_DIR}" --target="${HOME}" --verbose tmux
}

main() {
  stow_tmux
  bootstrap_tpm

  cat <<'NEXT'
[ok] tmux module installed.

Next steps:
  1. Start tmux or reload config: tmux source-file ~/.config/tmux/tmux.conf
  2. Inside tmux, press prefix + I to install TPM plugins.
  3. Use prefix + Ctrl-s / prefix + Ctrl-r for tmux-resurrect save/restore.
NEXT
}

main "$@"
