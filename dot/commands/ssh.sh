# shellcheck shell=bash
# dot ssh

cmd_ssh() {
  local email nested=0
  if [[ "${1:-}" == "--nested" ]]; then
    nested=1
  fi
  if [[ "$nested" -eq 0 ]]; then
    __header "SSH and commit signing"
  fi
  mkdir -p "$SSH_DIR"
  chmod 700 "$SSH_DIR"
  email="$(__git_email)"
  if [[ -f "$SSH_KEY" ]]; then
    __ok "SSH key already exists at $SSH_KEY"
  else
    __info "Creating an ed25519 key for $email"
    ssh-keygen -t ed25519 -C "$email" -f "$SSH_KEY" -N "" >/dev/null
    __ok "Created $SSH_KEY"
    __info "The key has no passphrase"
  fi
  chmod 600 "$SSH_KEY"
  chmod 644 "$SSH_PUB"
  __install_ssh_config
  __github_host_keys
  __ok "Pinned GitHub's host keys"
  __write_allowed_signers
  __ok "Wrote $ALLOWED_SIGNERS"
  if ! __register_github_signing_key; then
    true
  fi
  if ssh-add --apple-use-keychain "$SSH_KEY" >/dev/null 2>&1; then
    __ok "Added the key to the ssh-agent"
  else
    __warn "Could not add the key to the ssh-agent"
  fi
  __copy_public_key
  __info "Fingerprint: $(ssh-keygen -lf "$SSH_PUB")"
  __print_github_steps
}
