# shellcheck shell=bash disable=SC2034
# Paths and Rex locations. bin/dot sets DOTFILES_DIR before sourcing this file.

PACKAGES_FILE="$DOTFILES_DIR/packages/bundle"
SSH_DIR="$HOME/.ssh"
SSH_KEY="$SSH_DIR/id_ed25519"
SSH_PUB="$SSH_KEY.pub"
ALLOWED_SIGNERS="$SSH_DIR/allowed_signers"
LINK_PATH="$HOME/.local/bin/dot"
DOT_BIN="$DOTFILES_DIR/dot/bin/dot"
CODEX_SKILLS_LINK="${CODEX_HOME:-$HOME/.codex}/skills/dotfiles"

# Rex for Mac is a beta app outside the Brewfile, so a missing app is a skip, not a failure.
REX_DEFAULTS_DOMAIN="com.superlogical.rex"
REX_SETTINGS_FILE="$DOTFILES_DIR/home/.config/rex/macos-defaults.conf"
# Ghostty theme files from the Catppuccin port. Rex stores the filename as the theme name.
REX_THEME_NIGHT_FILE="$HOME/.config/rex/themes/catppuccin-macchiato"
REX_THEME_DAY_FILE="$HOME/.config/rex/themes/catppuccin-latte"
# The rex CLI ships inside the app. dot links it next to dot in ~/.local/bin.
REX_APP="/Applications/Rex Beta.app"
REX_CLI="$REX_APP/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
REX_CLI_LINK="$HOME/.local/bin/rex"

STOW_DOC_IGNORE='(^|/)(AGENTS|README)\.md'
