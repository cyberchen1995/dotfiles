#!/usr/bin/env bash

set -euo pipefail

MIN_TMUX_VERSION="3.2"

has_command() {
  command -v "$1" >/dev/null 2>&1
}

install_hint() {
  local command_name="$1"

  case "$(uname -s)" in
    Darwin)
      case "${command_name}" in
        git) echo "  macOS: xcode-select --install 或 brew install git" ;;
        stow) echo "  macOS: brew install stow" ;;
        tmux) echo "  macOS: brew install tmux" ;;
        zsh) echo "  macOS: brew install zsh" ;;
      esac
      ;;
    Linux)
      case "${command_name}" in
        git) echo "  Debian/Ubuntu: sudo apt update && sudo apt install git" ;;
        stow) echo "  Debian/Ubuntu: sudo apt update && sudo apt install stow" ;;
        tmux) echo "  Debian/Ubuntu: sudo apt update && sudo apt install tmux" ;;
        zsh) echo "  Debian/Ubuntu: sudo apt update && sudo apt install zsh" ;;
      esac
      ;;
    *)
      echo "  请使用当前系统的软件包管理器安装 ${command_name}"
      ;;
  esac
}

version_ge() {
  local actual="$1"
  local required="$2"

  awk -v actual="${actual}" -v required="${required}" '
    BEGIN {
      split(actual, a, ".")
      split(required, r, ".")
      for (i = 1; i <= 3; i++) {
        av = a[i] + 0
        rv = r[i] + 0
        if (av > rv) exit 0
        if (av < rv) exit 1
      }
      exit 0
    }
  '
}

check_required_commands() {
  local missing=0
  local command_name

  for command_name in git stow tmux zsh; do
    if has_command "${command_name}"; then
      echo "[ok] ${command_name}: $(command -v "${command_name}")"
    else
      echo "[missing] ${command_name}" >&2
      install_hint "${command_name}" >&2
      missing=1
    fi
  done

  return "${missing}"
}

check_tmux_version() {
  if ! has_command tmux; then
    return 1
  fi

  local version_text
  local version_number
  version_text="$(tmux -V)"
  version_number="$(printf '%s\n' "${version_text}" | awk '{print $2}' | sed 's/[^0-9.].*$//')"

  echo "[info] ${version_text}"

  if ! version_ge "${version_number}" "${MIN_TMUX_VERSION}"; then
    echo "[warn] tmux ${version_number} 低于 ${MIN_TMUX_VERSION}；Catppuccin v2 需要 tmux >= ${MIN_TMUX_VERSION}" >&2
    echo "       请手动使用 Homebrew、apt backports 或源码升级 tmux。" >&2
    return 1
  fi
}

check_terminfo() {
  if ! has_command infocmp; then
    echo "[warn] 未找到 infocmp，跳过 tmux-256color terminfo 检查" >&2
    return 0
  fi

  if infocmp tmux-256color >/dev/null 2>&1; then
    echo "[ok] terminfo: tmux-256color"
  else
    echo "[warn] 当前系统缺少 tmux-256color terminfo；颜色可能降级" >&2
    echo "       Debian/Ubuntu 可尝试安装 ncurses-term。" >&2
  fi
}

check_optional_clipboard() {
  case "$(uname -s)" in
    Darwin)
      if has_command pbcopy; then
        echo "[ok] clipboard: pbcopy"
      else
        echo "[warn] 未找到 pbcopy；macOS 剪贴板复制可能不可用" >&2
      fi
      ;;
    Linux)
      if has_command wl-copy || has_command xclip || has_command xsel; then
        echo "[ok] clipboard: found local Linux clipboard helper"
      else
        echo "[info] clipboard: 未找到 wl-copy/xclip/xsel；SSH 场景将主要依赖终端 OSC52 支持"
      fi
      ;;
  esac
}

main() {
  local failed=0

  check_required_commands || failed=1
  check_tmux_version || failed=1
  check_terminfo
  check_optional_clipboard

  if [ "${failed}" -ne 0 ]; then
    echo "[fail] tmux 模块检查未通过；请先处理上面的缺失项。" >&2
    return 1
  fi

  echo "[ok] tmux 模块检查通过"
}

main "$@"
