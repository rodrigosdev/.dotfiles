# shellcheck shell=bash
# Homebrew install and the Brewfile.

__brew_env() {
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

__ensure_brew() {
  local script
  if __have brew; then
    __ok "Homebrew is installed"
    return 0
  fi
  if ! __have curl; then
    __bad "curl is required to install Homebrew"
    return 1
  fi
  __info "Installing Homebrew. The installer asks you to press Return and may ask for your password."
  if ! script="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
    __bad "Could not download the Homebrew installer"
    return 1
  fi
  if ! /bin/bash -c "$script"; then
    __bad "Homebrew install failed"
    return 1
  fi
  __brew_env
  if ! __have brew; then
    __bad "Homebrew is not on PATH"
    return 1
  fi
  __ok "Homebrew is installed"
}

# Prints "formula<TAB>name" or "cask<TAB>name" for each Brewfile entry.
__brewfile_entries() {
  local line
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    if [[ "$line" =~ ^[[:space:]]*brew[[:space:]]+\"([^\"]+)\" ]]; then
      printf 'formula\t%s\n' "${BASH_REMATCH[1]}"
    elif [[ "$line" =~ ^[[:space:]]*cask[[:space:]]+\"([^\"]+)\" ]]; then
      printf 'cask\t%s\n' "${BASH_REMATCH[1]##*/}"
    fi
  done < "$PACKAGES_FILE"
}
