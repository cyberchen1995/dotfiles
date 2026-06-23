#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'USAGE'
Usage:
  ./install.sh          Check and install all enabled modules
  ./install.sh check    Run checks only
  ./install.sh tmux     Check and install the tmux module
  ./install.sh help     Show this help
USAGE
}

run_checks() {
  "${ROOT_DIR}/scripts/tmux/check.sh"
}

install_tmux() {
  "${ROOT_DIR}/scripts/tmux/check.sh"
  "${ROOT_DIR}/scripts/tmux/install.sh"
}

main() {
  local command="${1:-install}"

  case "${command}" in
    install)
      install_tmux
      ;;
    check)
      run_checks
      ;;
    tmux)
      install_tmux
      ;;
    help|-h|--help)
      usage
      ;;
    *)
      echo "Unknown command: ${command}" >&2
      usage >&2
      return 2
      ;;
  esac
}

main "$@"
