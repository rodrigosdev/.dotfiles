# shellcheck shell=bash
# Grok from the official installer.

__install_grok() {
  if ! __have curl; then
    __bad "curl is required to install Grok"
    return 1
  fi
  __info "Installing Grok from https://x.ai/cli/install.sh"
  # The login shell is Fish. The installer writes ~/.grok/bin into that config.
  if curl -fsSL https://x.ai/cli/install.sh | SHELL="/opt/homebrew/bin/fish" bash; then
    __ok "Grok is installed"
  else
    __bad "Grok install failed"
    return 1
  fi
  rm -f "$DOTFILES_DIR"/home/.config/fish/config.fish.bak.*
}
