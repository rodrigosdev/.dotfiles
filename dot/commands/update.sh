# shellcheck shell=bash
# dot update

# Like init, a failed step does not stop the later ones. The exit status is 1 at the end.
cmd_update() {
  local kind name outdated upgraded=0 failed=0
  __header "Updating packages"
  if ! __have brew; then
    __bad "Homebrew is not installed. Run: dot init"
    return 1
  fi
  brew update || failed=1
  if brew bundle --file="$PACKAGES_FILE"; then
    __ok "Brewfile packages are installed"
  else
    __bad "Some packages failed to install"
    failed=1
  fi
  __header "Node.js"
  __ensure_node || failed=1
  outdated="$(brew outdated --formula --quiet || true)"
  while IFS=$'\t' read -r kind name; do
    [[ "$kind" == formula ]] || continue
    if printf '%s\n' "$outdated" | grep -qxF "$name"; then
      __info "Upgrading $name"
      brew upgrade "$name" || failed=1
      upgraded=1
    fi
  done < <(__brewfile_entries)
  if [[ "$upgraded" -eq 0 ]]; then
    __ok "Formulae are current"
  fi
  outdated="$(brew outdated --cask --quiet || true)"
  local found=0
  while IFS=$'\t' read -r kind name; do
    [[ "$kind" == cask ]] || continue
    if printf '%s\n' "$outdated" | grep -qxF "$name"; then
      __warn "Cask $name is outdated. Upgrade with: brew upgrade --cask $name"
      found=1
    fi
  done < <(__brewfile_entries)
  if [[ "$found" -eq 0 ]]; then
    __ok "Casks from the Brewfile are current"
  fi
  __header "Linking configs"
  if __stow; then
    __ok "Linked home/ onto $HOME"
  else
    __bad "Could not link configs"
    failed=1
  fi
  __header "OpenMono"
  __install_openmono || failed=1
  __header "Rex"
  __setup_rex || failed=1
  [[ "$failed" -eq 0 ]]
}
