# shellcheck shell=bash
# dot packages

cmd_packages() {
  local kind name installed missing=0
  if [[ ! -f "$PACKAGES_FILE" ]]; then
    __bad "Missing Brewfile at $PACKAGES_FILE"
    return 1
  fi
  if ! __have brew; then
    __bad "Homebrew is not installed. Run: dot init"
    return 1
  fi
  __header "Brewfile"
  local formulae casks
  formulae="$(brew list --formula)"
  casks="$(brew list --cask)"
  while IFS=$'\t' read -r kind name; do
    if [[ "$kind" == formula ]]; then
      installed="$formulae"
    else
      installed="$casks"
    fi
    if printf '%s\n' "$installed" | grep -qxF "$name"; then
      __ok "$kind $name"
    else
      __bad "$kind $name is not installed"
      missing=$((missing + 1))
    fi
  done < <(__brewfile_entries)
  if [[ "$missing" -gt 0 ]]; then
    __info "Install what is missing with: dot init"
    return 1
  fi
  __ok "Brewfile packages are installed"
}
