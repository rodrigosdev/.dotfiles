# shellcheck shell=bash
# Small helpers shared by the commands.

__have() { command -v "$1" >/dev/null 2>&1; }

__git_email() {
  local email
  email="$(git config --global --get user.email 2>/dev/null || true)"
  if [[ -z "$email" ]]; then
    email="hello@rodrigosantos.dev"
  fi
  printf '%s\n' "$email"
}

__mode() { stat -f '%Lp' "$1"; }
