# shellcheck shell=bash
# dot stow

cmd_stow() {
  __header "Linking configs"
  __stow
  __ok "Linked home/ onto $HOME"
}
