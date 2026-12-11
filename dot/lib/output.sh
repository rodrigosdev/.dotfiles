# shellcheck shell=bash disable=SC2034
# Terminal colors and the lines dot prints.

if [[ -t 1 ]]; then
  # Palette indices, so the output follows the Catppuccin palette Rex loaded.
  ACCENT=$'\033[35m'
  OKC=$'\033[32m'
  BADC=$'\033[31m'
  WARNC=$'\033[33m'
  INFOC=$'\033[36m'
  MUTED=$'\033[90m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  ACCENT='' OKC='' BADC='' WARNC='' INFOC='' MUTED='' BOLD='' RESET=''
fi

__header() { printf '\n%s==>%s %s%s%s\n' "$BOLD$ACCENT" "$RESET" "$BOLD" "$1" "$RESET"; }

__ok() { printf '%s✓%s %s\n' "$OKC" "$RESET" "$1"; }

__bad() { printf '%s✗%s %s\n' "$BADC" "$RESET" "$1" >&2; }

__warn() { printf '%s⚠%s %s\n' "$WARNC" "$RESET" "$1"; }

__info() { printf '%sℹ%s %s\n' "$INFOC" "$RESET" "$1"; }

__step() { printf '\n%s[%s/%s]%s %s\n' "$BOLD" "$1" "$2" "$RESET" "$3"; }
