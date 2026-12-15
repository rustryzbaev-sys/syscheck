#!/bin/bash
# syscheck.sh — вывод информации о системе в text или json

FORMAT="text"

# Парсинг аргументов
while [[ $# -gt 0 ]]; do
  case "$1" in
    --format)
      FORMAT="$2"
      shift 2
      ;;
    --format=*)
      FORMAT="${1#*=}"
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

# Сбор данных
HOSTNAME=$(hostname)
if command -v sw_vers &>/dev/null; then
  MACOS=$(sw_vers -productVersion)
else
  MACOS="not macOS"
fi
ARCH=$(uname -m)
DISK=$(df -h / | awk 'NR==2 {print $4}')
if command -v brew &>/dev/null; then
  BREW=$(brew --version | head -n1)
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
  "hostname": "$HOSTNAME",
  "macOS": "$MACOS",
  "architecture": "$ARCH",
  "disk_free": "$DISK",
  "homebrew": "$BREW",
  "python3": "$PYTHON",
  "node": "$NODE"
}
JSON
    ;;
  *)
    echo "Unknown format: $FORMAT" >&2
    exit 1
    ;;
esac
