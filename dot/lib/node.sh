# shellcheck shell=bash
# Node.js LTS through fnm. Corepack stays off.

# Installs the latest Node.js LTS with fnm. fnm sets it as the default only
# when no default exists, so a later run leaves a chosen default in place.
# Node builds stay in fnm's own directory. Corepack stays off because the
# Brewfile owns pnpm.
__ensure_node() {
  local remote version
  if ! __have fnm; then
    __bad "fnm is not installed"
    return 1
  fi
  if ! remote="$(fnm list-remote --lts --latest)"; then
    __bad "Could not find the Node.js LTS"
    return 1
  fi
  remote="${remote%% *}"
  if [[ ! "$remote" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    __bad "Could not find the Node.js LTS"
    return 1
  fi
  if ! fnm list | grep -Eq "(^|[[:space:]])${remote}([[:space:]]|$)"; then
    if ! fnm install --lts --progress never; then
      __bad "Could not install Node.js $remote"
      return 1
    fi
  fi
  version="$(fnm default 2>/dev/null || true)"
  if [[ -z "$version" ]]; then
    __bad "No default Node.js version is set"
    return 1
  fi
  __ok "Node.js default is $version"
}
