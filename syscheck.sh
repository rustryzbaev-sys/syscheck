#!/bin/bash
# syscheck.sh — вывод информации о системе в text или json

set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: syscheck.sh [--format text|json] [--help]

Options:
  --format text|json   Output format (default: text)
  --format=text|json   Same, using '=' syntax
  -h, --help           Show this help and exit
USAGE
}

FORMAT="text"

# Парсинг аргументов
while [[ $# -gt 0 ]]; do
  case "$1" in
    --format)
      if [[ $# -lt 2 ]]; then
        echo "error: --format requires a value (text|json)" >&2
        exit 1
      fi
      FORMAT="$2"
      shift 2
      ;;
    --format=*)
      FORMAT="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# Экранирование значения для вставки в JSON
json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

# Сбор данных
# SC_HOSTNAME позволяет переопределить hostname (используется в тестах)
HOSTNAME="${SC_HOSTNAME:-$(hostname)}"
if command -v sw_vers &>/dev/null; then
  MACOS=$(sw_vers -productVersion)
else
  MACOS="not macOS"
fi
ARCH=$(uname -m)
DISK=$(df -h / | awk 'NR==2 {print $4}')
if command -v brew &>/dev/null; then
  # Без пайпа: head -1 мог бы убить brew по SIGPIPE при set -o pipefail
  BREW=$(brew --version 2>/dev/null) || BREW="not installed"
  BREW="${BREW%%$'\n'*}"
else
  BREW="not installed"
fi
if command -v python3 &>/dev/null; then
  PYTHON=$(python3 --version 2>&1)
else
  PYTHON="not installed"
fi
if command -v node &>/dev/null; then
  NODE=$(node --version 2>&1)
else
  NODE="not installed"
fi

# Вывод
case "$FORMAT" in
  text)
    echo "hostname: $HOSTNAME"
    echo "macOS: $MACOS"
    echo "architecture: $ARCH"
    echo "disk_free: $DISK"
    echo "homebrew: $BREW"
    echo "python3: $PYTHON"
    echo "node: $NODE"
    ;;
  json)
    cat <<JSON
{
  "hostname": "$(json_escape "$HOSTNAME")",
  "macOS": "$(json_escape "$MACOS")",
  "architecture": "$(json_escape "$ARCH")",
  "disk_free": "$(json_escape "$DISK")",
  "homebrew": "$(json_escape "$BREW")",
  "python3": "$(json_escape "$PYTHON")",
  "node": "$(json_escape "$NODE")"
}
JSON
    ;;
  *)
    echo "Unknown format: $FORMAT" >&2
    exit 1
    ;;
esac
