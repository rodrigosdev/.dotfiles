# shellcheck shell=bash
# dot init

cmd_init() {
  local skip_ssh=0 total=8 step=0 failed=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -h|--help) cmd_help; return 0 ;;
      --skip-ssh) skip_ssh=1 ;;
      *) __bad "Unknown option: $1"; return 1 ;;
    esac
    shift
  done
  if [[ "$skip_ssh" -eq 0 ]]; then
    total=9
  fi
  __header "Setup"

  step=$((step + 1))
  __step "$step" "$total" "Homebrew"
  if ! __ensure_brew; then
    return 1
  fi

  step=$((step + 1))
  __step "$step" "$total" "Brewfile packages"
  if [[ ! -f "$PACKAGES_FILE" ]]; then
    __bad "Missing Brewfile at $PACKAGES_FILE"
    return 1
  fi
  if brew bundle --file="$PACKAGES_FILE"; then
    __ok "Brewfile packages are installed"
  else
    __bad "Some packages failed to install"
    failed=1
  fi

  step=$((step + 1))
  __step "$step" "$total" "Node.js"
  if __ensure_node; then
    true
  else
    failed=1
  fi

  step=$((step + 1))
  __step "$step" "$total" "Configs"
  if __stow; then
    __ok "Linked home/ onto $HOME"
  else
    __bad "Could not link configs"
    failed=1
  fi

  step=$((step + 1))
  __step "$step" "$total" "Fish"
  if __setup_fish_shell; then
    true
  else
    failed=1
  fi

  step=$((step + 1))
  __step "$step" "$total" "Grok"
  if __install_grok; then
    true
  else
    failed=1
  fi

  step=$((step + 1))
  __step "$step" "$total" "OpenMono"
  if __install_openmono; then
    true
  else
    failed=1
  fi

  step=$((step + 1))
  __step "$step" "$total" "Rex"
  if __setup_rex; then
    true
  else
    failed=1
  fi

  if [[ "$skip_ssh" -eq 0 ]]; then
    step=$((step + 1))
    __step "$step" "$total" "SSH and commit signing"
    if cmd_ssh --nested; then
      true
    else
      failed=1
    fi
  fi

  if [[ "$failed" -ne 0 ]]; then
    return 1
  fi
  __header "Setup finished"
}
