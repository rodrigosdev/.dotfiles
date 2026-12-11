# shellcheck shell=bash
# GitHub SSH key, client config, and commit signing.

__github_ssh_message() {
  ssh -o BatchMode=yes -o ConnectTimeout=8 -T git@github.com 2>&1 || true
}

__github_ssh_block() {
  cat <<'EOF'
# >>> dot github >>>
# GitHub. The private key is ~/.ssh/id_ed25519, created by `dot ssh`.
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519
  IdentitiesOnly yes
  AddKeysToAgent yes
  UseKeychain yes
# <<< dot github <<<
EOF
}

__install_ssh_config() {
  local dest="$SSH_DIR/config"
  local tmp
  mkdir -p "$SSH_DIR"
  chmod 700 "$SSH_DIR"
  tmp="$(mktemp)"
  if [[ -f "$dest" ]] && grep -q '# >>> dot github >>>' "$dest"; then
    awk '
      BEGIN { skip = 0 }
      $0 == "# >>> dot github >>>" { skip = 1; next }
      $0 == "# <<< dot github <<<" { skip = 0; next }
      skip == 0 { print }
    ' "$dest" > "$tmp"
    if [[ -s "$tmp" && -n "$(tail -c 1 "$tmp" || true)" ]]; then
      printf '\n' >> "$tmp"
    fi
    if [[ -s "$tmp" ]]; then
      printf '\n' >> "$tmp"
    fi
    __github_ssh_block >> "$tmp"
    install -m 600 "$tmp" "$dest"
    rm -f "$tmp"
    __ok "Refreshed the GitHub host in SSH config"
    return 0
  fi
  if [[ -f "$dest" ]]; then
    cat "$dest" > "$tmp"
    if [[ -s "$tmp" && -n "$(tail -c 1 "$tmp" || true)" ]]; then
      printf '\n' >> "$tmp"
    fi
    if [[ -s "$tmp" ]]; then
      printf '\n' >> "$tmp"
    fi
    __github_ssh_block >> "$tmp"
    install -m 600 "$tmp" "$dest"
    rm -f "$tmp"
    __ok "Added the GitHub host to SSH config"
    return 0
  fi
  __github_ssh_block > "$tmp"
  install -m 600 "$tmp" "$dest"
  rm -f "$tmp"
  __ok "Installed SSH config"
}

__github_host_keys() {
  local known="$SSH_DIR/known_hosts"
  local line
  touch "$known"
  chmod 644 "$known"
  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    if ! grep -qxF "$line" "$known"; then
      printf '%s\n' "$line" >> "$known"
    fi
  done <<'EOF'
github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
github.com ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=
github.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCj7ndNxQowgcQnjshcLrqPEiiphnt+VTTvDP6mHBL9j1aNUkY4Ue1gvwnGLVlOhGeYrnZaMgRK6+PKCUXaDbC7qtbW8gIkhL7aGCsOr/C56SJMy/BCZfxd1nWzAOxSDPgVsmerOBYfNqltV9/hWCqBywINIR+5dIg6JTJ72pcEpEjcYgXkE2YEFXV1JHnsKgbLWNlhScqb2UmyRkQyytRLtL+38TGxkxCflmO+5Z8CSSNY7GidjMIZ7Q4zMjA2n1nGrlTDkzwDCsw+wqFPGQA179cnfGWOWRVruj16z6XyvxvjJwbz0wQZ75XK5tKSb7FNyeIEs4TT4jk+S4dhPeAUC5y+bDYirYgM4GC7uEnztnZyaVWQ7B381AK4Qdrwt51ZqExKbQpTUNn+EjqoTwvqNj4kqx5QUCI0ThS/YkOxJCXmPUWZbhjpCg56i+2aB6CmK2JGhn57K5mj0MNdBXA4/WnwH6XoPWJzK5Nyu2zB3nAZp+S5hpQs+p1vN1/wsjk=
EOF
}

__write_allowed_signers() {
  local email key_type key_data
  email="$(__git_email)"
  read -r key_type key_data _ < "$SSH_PUB"
  printf '%s namespaces="git" %s %s\n' "$email" "$key_type" "$key_data" > "$ALLOWED_SIGNERS"
  chmod 644 "$ALLOWED_SIGNERS"
}

__copy_public_key() {
  if pbcopy < "$SSH_PUB"; then
    __ok "Copied the public key to the clipboard"
  else
    __warn "Could not copy the public key. It is at $SSH_PUB"
  fi
}

# Type and key material, without the comment. GitHub stores that pair.
__ssh_pubkey_blob() {
  local key_type key_data
  read -r key_type key_data _ < "$SSH_PUB"
  printf '%s %s\n' "$key_type" "$key_data"
}

# Prints one of: present, missing, login, scope, error, nokey.
__signing_key_state() {
  local out err blob
  if [[ ! -f "$SSH_PUB" ]]; then
    printf 'nokey\n'
    return 0
  fi
  if ! __have gh || ! gh auth status >/dev/null 2>&1; then
    printf 'login\n'
    return 0
  fi
  out="$(mktemp)"
  err="$(mktemp)"
  if ! gh api user/ssh_signing_keys --jq '.[] | .key' >"$out" 2>"$err"; then
    if grep -q 'admin:ssh_signing_key' "$err"; then
      printf 'scope\n'
    else
      printf 'error\n'
    fi
    rm -f "$out" "$err"
    return 0
  fi
  blob="$(__ssh_pubkey_blob)"
  if grep -Fq -- "$blob" "$out"; then
    printf 'present\n'
  else
    printf 'missing\n'
  fi
  rm -f "$out" "$err"
}

__check_github_signing_key() {
  case "$(__signing_key_state)" in
    present)
      __ok "GitHub has this key as a signing key"
      ;;
    missing)
      __bad "This key is not a GitHub signing key, so commits stay unverified. Run: dot ssh"
      return 1
      ;;
    login)
      __bad "GitHub CLI is not logged in, so the signing key cannot be checked. Run: gh auth login"
      return 1
      ;;
    scope)
      __bad "GitHub token cannot read signing keys. Run: gh auth refresh -h github.com -s admin:ssh_signing_key"
      return 1
      ;;
    nokey)
      ;;
    *)
      __bad "Could not list GitHub signing keys"
      return 1
      ;;
  esac
}

__register_github_signing_key() {
  local title
  case "$(__signing_key_state)" in
    present)
      __ok "GitHub already has this signing key"
      ;;
    missing)
      title="$(__git_email)"
      if gh ssh-key add "$SSH_PUB" --type signing --title "$title"; then
        __ok "Added the public key as a GitHub signing key"
      else
        __warn "Could not add the GitHub signing key"
        return 1
      fi
      ;;
    login)
      __warn "Log in the GitHub CLI, then run dot ssh again: gh auth login"
      return 1
      ;;
    scope)
      __warn "GitHub token cannot manage signing keys. Run: gh auth refresh -h github.com -s admin:ssh_signing_key"
      return 1
      ;;
    nokey)
      __bad "Public key is missing"
      return 1
      ;;
    *)
      __warn "Could not list GitHub signing keys"
      return 1
      ;;
  esac
}

__print_github_steps() {
  local message pending=0
  if [[ ! -f "$SSH_PUB" ]]; then
    return 0
  fi
  message="$(__github_ssh_message)"
  if [[ "$message" != *"successfully authenticated"* ]]; then
    pending=1
  fi
  if ! __have gh || ! gh auth status >/dev/null 2>&1; then
    pending=1
  fi
  if [[ "$pending" -eq 0 ]]; then
    __ok "GitHub accepts the SSH key"
    __ok "GitHub CLI is logged in"
    return 0
  fi
  printf '\n%sStill needs your GitHub account%s\n' "$BOLD" "$RESET"
  if [[ "$message" == *"successfully authenticated"* ]]; then
    __ok "GitHub accepts the SSH key"
  else
    __warn "Add the public key as an authentication and signing key"
    printf '  https://github.com/settings/ssh/new\n'
  fi
  if __have gh && gh auth status >/dev/null 2>&1; then
    __ok "GitHub CLI is logged in"
  else
    __warn "Log in the GitHub CLI: gh auth login"
  fi
}
