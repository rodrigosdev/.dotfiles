# shellcheck shell=bash
# dot link and dot unlink

cmd_link() {
  mkdir -p "$HOME/.local/bin"
  if [[ -e "$LINK_PATH" && ! -L "$LINK_PATH" ]]; then
    __bad "Refusing to replace $LINK_PATH"
    return 1
  fi
  ln -sfn "$DOT_BIN" "$LINK_PATH"
  __ok "Linked $LINK_PATH"
}

cmd_unlink() {
  if [[ -L "$LINK_PATH" ]] && [[ "$(realpath "$LINK_PATH")" == "$(realpath "$DOT_BIN")" ]]; then
    rm "$LINK_PATH"
    __ok "Removed $LINK_PATH"
    return 0
  fi
  __warn "No dot link at $LINK_PATH"
}
