# shellcheck shell=bash
# Fish as the login shell, then Fisher.

# chsh rejects a shell that is not listed in /etc/shells. sudo chsh would change root.
__setup_fish_shell() {
  local fish_path
  if ! __have fish; then
    __bad "Fish is not installed"
    return 1
  fi
  fish_path="$(command -v fish)"

  if ! grep -qxF "$fish_path" /etc/shells; then
    __info "Adding Fish to /etc/shells"
    if [[ -s /etc/shells ]] && [[ -n "$(tail -c 1 /etc/shells 2>/dev/null || true)" ]]; then
      printf '\n%s\n' "$fish_path" | sudo tee -a /etc/shells >/dev/null || return 1
    else
      printf '%s\n' "$fish_path" | sudo tee -a /etc/shells >/dev/null || return 1
    fi
    __ok "Added Fish to /etc/shells"
  fi

  if [[ "${SHELL:-}" != "$fish_path" ]]; then
    __info "Setting Fish as the default shell"
    if ! chsh -s "$fish_path"; then
      __bad "Could not change the default shell"
      return 1
    fi
    __ok "Default shell changed to Fish"
    __info "Log out and back in for the change to take effect"
  else
    __ok "Fish is already the default shell"
  fi

  __info "Installing Fish plugins"
  if fish -c "fisher install jhillyerd/plugin-git" 2>/dev/null; then
    __ok "Fish plugins installed"
  else
    __warn "Could not install some Fish plugins"
  fi
}
