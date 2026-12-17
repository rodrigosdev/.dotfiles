# shellcheck shell=bash
# dot doctor

cmd_doctor() {
  local failed=0 face email key_data version night_id day_id dark_id light_id
  __header "Tools"
  if __have brew; then __ok "Homebrew"; else __bad "Homebrew is not installed. Run: dot init"; failed=1; fi
  if __have git; then __ok "git ($(git --version | awk '{print $3}'))"; else __bad "git is not installed"; failed=1; fi
  if __have stow; then __ok "stow"; else __bad "stow is not installed"; failed=1; fi
  if __have fish; then __ok "fish"; else __bad "fish is not installed"; failed=1; fi
  if __have starship; then __ok "starship"; else __bad "starship is not installed"; failed=1; fi
  if __have gh; then __ok "gh"; else __bad "gh is not installed"; failed=1; fi
  if __have fnm; then
    __ok "fnm ($(fnm --version | awk '{print $2}'))"
    version="$(fnm default 2>/dev/null || true)"
    if [[ -n "$version" ]]; then
      __ok "Node.js default is $version"
    else
      __bad "No default Node.js version. Run: dot update"
      failed=1
    fi
  else
    __bad "fnm is not installed. Run: dot update"
    failed=1
  fi
  if __have git-lfs || git lfs version >/dev/null 2>&1; then
    __ok "git-lfs"
  else
    __bad "git-lfs is not installed"
    failed=1
  fi
  if [[ -x "$HOME/.grok/bin/grok" ]]; then
    __ok "grok ($("$HOME/.grok/bin/grok" --version | awk 'NR==1 { print $2 }'))"
  else
    __bad "grok is not installed. Run: dot grok"
    failed=1
  fi

  __header "Shell and font"
  if __have fish && [[ "${SHELL:-}" == "$(command -v fish)" ]]; then
    __ok "Fish is the default shell"
  elif __have fish; then
    __warn "Fish is not the default shell"
  fi
  local font_missing=0
  while IFS= read -r face; do
    if __font_present "$face"; then
      __ok "$face"
    else
      __bad "$face is not installed"
      font_missing=1
      failed=1
    fi
  done < <(__openmono_faces)
  if [[ "$font_missing" -eq 1 ]]; then
    __info "Run: dot update"
  fi

  __header "Links"
  local tracked
  while IFS= read -r tracked; do
    [[ "$(basename "$tracked")" == .DS_Store ]] && continue
    if __is_doc "$tracked"; then
      if [[ -L "$HOME/${tracked#home/}" ]]; then
        __bad "$HOME/${tracked#home/} should not be linked. Run: dot stow"
        failed=1
      fi
      continue
    fi
    __check_link "$HOME/${tracked#home/}" || failed=1
  done < <(git -C "$DOTFILES_DIR" ls-files home)
  if __codex_skills_linked; then
    __ok "$CODEX_SKILLS_LINK"
  else
    __bad "$CODEX_SKILLS_LINK does not link to this repo's home/.agents/skills. Run: dot stow"
    failed=1
  fi
  if [[ -L "$HOME/.claude/skills" && "$(readlink "$HOME/.claude/skills")" == "../.agents/skills" ]]; then
    __ok "$HOME/.claude/skills"
  else
    __bad "$HOME/.claude/skills does not link to ~/.agents/skills. Run: dot stow"
    failed=1
  fi
  if [[ -L "$LINK_PATH" ]] && [[ "$(realpath "$LINK_PATH")" == "$(realpath "$DOT_BIN")" ]]; then
    __ok "$LINK_PATH"
  else
    __warn "dot is not on PATH yet. Run: dot link"
  fi

  __header "Rex"
  if [[ -x "$REX_CLI" ]] && ! __have rex; then
    __warn "The rex CLI is not on PATH. Run: dot rex"
  elif ! __have rex; then
    __warn "Rex is not installed"
  else
    if rex config check >/dev/null 2>&1; then
      __ok "Rex config loads without errors"
    else
      __bad "Rex config has errors. Run: rex config check"
      failed=1
    fi
    night_id="$(__rex_theme_id "Catppuccin Macchiato" catppuccin-macchiato || true)"
    day_id="$(__rex_theme_id "Catppuccin Latte" catppuccin-latte || true)"
    if [[ -n "$night_id" && -n "$day_id" ]]; then
      __ok "Rex themes Catppuccin Macchiato and Catppuccin Latte are imported"
      dark_id="$(defaults read "$REX_DEFAULTS_DOMAIN" Workspace.darkThemeID 2>/dev/null || true)"
      light_id="$(defaults read "$REX_DEFAULTS_DOMAIN" Workspace.lightThemeID 2>/dev/null || true)"
      if [[ "$dark_id" == "$night_id" && "$light_id" == "$day_id" ]]; then
        __ok "Rex uses Catppuccin Macchiato in dark mode and Catppuccin Latte in light mode"
      else
        __warn "Rex light and dark themes are not Catppuccin Latte and Catppuccin Macchiato. Run: dot rex"
      fi
    else
      __warn "Rex themes Catppuccin Macchiato and Catppuccin Latte are not both imported. Run: dot rex"
    fi
    if rex terminfo status 2>/dev/null | grep -q '^Ready:'; then
      __ok "Rex terminfo is set up"
    else
      __warn "Rex terminfo is not set up. Run: dot rex"
    fi
  fi

  __header "Git"
  if [[ -e "$HOME/.gitconfig" ]]; then
    __bad "$HOME/.gitconfig exists, so Git ignores ~/.config/git/config"
    failed=1
  else
    __ok "No ~/.gitconfig"
  fi
  email="$(__git_email)"
  if [[ -n "$(git config --global --get user.name || true)" && -n "$(git config --global --get user.email || true)" ]]; then
    __ok "Identity is $(git config --global --get user.name) <$email>"
  else
    __bad "Git identity is incomplete"
    failed=1
  fi
  if [[ "$(git config --global --get gpg.format || true)" == "ssh" \
    && "$(git config --global --get commit.gpgsign || true)" == "true" \
    && "$(git config --global --get tag.gpgsign || true)" == "true" ]]; then
    __ok "Commits and tags sign with SSH"
  else
    __bad "SSH commit signing is not fully enabled"
    failed=1
  fi
  local signing signers
  signing="$(git config --global --get user.signingkey || true)"
  case "$signing" in
    '~/.ssh/id_ed25519.pub'|"$HOME/.ssh/id_ed25519.pub")
      __ok "Signing key is ~/.ssh/id_ed25519.pub"
      ;;
    *)
      __bad "user.signingKey is not ~/.ssh/id_ed25519.pub"
      failed=1
      ;;
  esac
  signers="$(git config --global --get gpg.ssh.allowedSignersFile || true)"
  case "$signers" in
    '~/.ssh/allowed_signers'|"$HOME/.ssh/allowed_signers")
      __ok "Allowed signers file is ~/.ssh/allowed_signers"
      ;;
    *)
      __bad "gpg.ssh.allowedSignersFile is not set"
      failed=1
      ;;
  esac
  if [[ -f "$SSH_PUB" && -f "$ALLOWED_SIGNERS" ]]; then
    read -r _ key_data _ < "$SSH_PUB"
    if grep -Fq -- "$email" "$ALLOWED_SIGNERS" && grep -Fq -- "$key_data" "$ALLOWED_SIGNERS"; then
      __ok "Allowed signers match $email"
    else
      __bad "Allowed signers do not match the current key. Run: dot ssh"
      failed=1
    fi
  else
    __bad "Signing files are missing. Run: dot ssh"
    failed=1
  fi
  if ! __check_github_signing_key; then
    failed=1
  fi

  __header "SSH"
  if [[ -f "$SSH_KEY" && -f "$SSH_PUB" ]]; then
    __ok "Key exists at $SSH_KEY"
    if [[ "$(__mode "$SSH_DIR")" == "700" && "$(__mode "$SSH_KEY")" == "600" ]]; then
      __ok "Permissions are 700 on ~/.ssh and 600 on the private key"
    else
      __bad "SSH permissions are too open"
      failed=1
    fi
  else
    __bad "SSH key is missing. Run: dot ssh"
    failed=1
  fi
  if [[ -f "$SSH_DIR/config" ]] && grep -q 'IdentityFile ~/.ssh/id_ed25519' "$SSH_DIR/config"; then
    __ok "SSH config uses the GitHub key"
  else
    __bad "SSH config is missing the GitHub key. Run: dot ssh"
    failed=1
  fi
  if [[ -f "$SSH_DIR/known_hosts" ]] && grep -q '^github.com ssh-ed25519 ' "$SSH_DIR/known_hosts"; then
    __ok "GitHub host key is pinned"
  else
    __bad "GitHub host key is not pinned. Run: dot ssh"
    failed=1
  fi
  if [[ -f "$SSH_KEY" ]]; then
    case "$(realpath "$SSH_KEY")" in
      "$DOTFILES_DIR"/*)
        __bad "The private key is inside the repo"
        failed=1
        ;;
    esac
  fi

  if [[ "$failed" -ne 0 ]]; then
    printf '\n'
    __bad "Doctor found problems"
    __print_github_steps
    return 1
  fi
  printf '\n'
  __ok "Local setup looks right"
  __print_github_steps
}
