# shellcheck shell=bash
# Rex app settings, themes, config reload, and terminfo.

# Writes each macos-defaults.conf line whose value differs from the app's.
__apply_rex_settings() {
  local key type value current expected changed=0
  while read -r key type value; do
    [[ -z "$key" || "$key" == \#* ]] && continue
    current="$(defaults read "$REX_DEFAULTS_DOMAIN" "$key" 2>/dev/null || true)"
    expected="$value"
    if [[ "$type" == bool ]]; then
      if [[ "$value" == true ]]; then expected=1; else expected=0; fi
    fi
    [[ "$current" == "$expected" ]] && continue
    if ! defaults write "$REX_DEFAULTS_DOMAIN" "$key" "-$type" "$value"; then
      __bad "Could not write the Rex setting $key"
      return 1
    fi
    changed=$((changed + 1))
  done < "$REX_SETTINGS_FILE"
  if [[ "$changed" -eq 0 ]]; then
    __ok "Rex app settings match macos-defaults.conf"
  else
    __ok "Wrote $changed Rex app setting(s). Relaunch Rex to apply them"
  fi
}

# Checks init.lua, then reloads it when a server is running.
__reload_rex_config() {
  if ! rex config check >/dev/null 2>&1; then
    __bad "Rex config has errors. Run: rex config check"
    return 1
  fi
  if rex --autostart=false config reload >/dev/null 2>&1; then
    __ok "Rex config is valid and reloaded"
  else
    __ok "Rex config is valid"
  fi
}

# The custom-theme blob. Rex has no command that lists themes, and each import
# adds another copy, so dot reads the app defaults.
__rex_custom_themes() {
  defaults export "$REX_DEFAULTS_DOMAIN" - 2>/dev/null \
    | plutil -convert xml1 -o - - 2>/dev/null \
    | awk '/<key>Workspace.customThemes<\/key>/ { f = 1; next } f && /<\/data>/ { f = 0 } f && !/<data>/ { print }' \
    | base64 -D 2>/dev/null
}

# Prints the stored name of the first custom theme whose name is one of the arguments.
__rex_theme_name() {
  local json name found
  json="$(__rex_custom_themes 2>/dev/null || true)"
  [[ -n "$json" ]] || return 1
  for name in "$@"; do
    found="$(printf '%s' "$json" | jq -r --arg n "$name" '[.[] | select(.name == $n) | .name][0] // empty' 2>/dev/null || true)"
    if [[ -n "$found" ]]; then
      printf '%s\n' "$found"
      return 0
    fi
  done
  return 1
}

# Prints the id of that theme.
__rex_theme_id() {
  local json name found
  json="$(__rex_custom_themes 2>/dev/null || true)"
  [[ -n "$json" ]] || return 1
  for name in "$@"; do
    found="$(printf '%s' "$json" | jq -r --arg n "$name" '[.[] | select(.name == $n) | .id][0] // empty' 2>/dev/null || true)"
    if [[ -n "$found" ]]; then
      printf '%s\n' "$found"
      return 0
    fi
  done
  return 1
}

# Prints the ID of the one connected Rex app. Fails when there is none or more than one.
# The server can keep listing an app that has quit, so clients whose pid is gone are skipped.
__rex_app_client() {
  local ids="" id pid
  while read -r id pid; do
    if [[ -z "$pid" ]] || kill -0 "$pid" 2>/dev/null; then
      ids+="${ids:+$'\n'}$id"
    fi
  done < <(rex client ls --json 2>/dev/null | jq -r '.clients[] | select(.info.kind == "app") | "\(.client_id) \(.principal.pid // "")"' 2>/dev/null || true)
  [[ -n "$ids" && "$(printf '%s\n' "$ids" | wc -l | tr -d ' ')" -eq 1 ]] || return 1
  printf '%s\n' "$ids"
}

# Imports one theme file unless a theme with one of the given names exists.
# The import also selects the theme, so the caller sets the light and dark slots after.
__import_rex_theme_file() {
  local file="$1" label="$2"
  shift 2
  local client out
  if __rex_theme_name "$@" >/dev/null; then
    __ok "Rex theme $label is imported"
    return 0
  fi
  if [[ ! -f "$file" ]]; then
    __bad "Rex theme file is missing: $file"
    return 1
  fi
  if ! client="$(__rex_app_client)"; then
    __warn "Open Rex on this Mac, then run: dot rex"
    return 0
  fi
  if out="$(rex -C "$client" "do" client.theme.import path="$file" 2>&1)"; then
    __ok "Imported Rex theme $label"
  else
    __bad "Rex theme import failed: $out"
    case "$out" in
      *"not accepting actions"*) __info "Turn on Remote Control in Rex Settings under Rex Server, then run: dot rex" ;;
    esac
    return 1
  fi
}

# Points the dark or light slot at an imported theme. slot is dark or light.
__select_rex_theme() {
  local slot="$1" label="$2"
  shift 2
  local name id current key client
  name="$(__rex_theme_name "$@")" || return 0
  id="$(__rex_theme_id "$@")" || return 0
  if [[ "$slot" == dark ]]; then
    key="Workspace.darkThemeID"
  else
    key="Workspace.lightThemeID"
  fi
  current="$(defaults read "$REX_DEFAULTS_DOMAIN" "$key" 2>/dev/null || true)"
  if [[ "$current" == "$id" ]]; then
    __ok "Rex $slot theme is $label"
    return 0
  fi
  if ! client="$(__rex_app_client)"; then
    __warn "Open Rex on this Mac, then run: dot rex"
    return 0
  fi
  if rex -C "$client" "do" "client.setting.themes.${slot}.palette" value="$name" >/dev/null 2>&1; then
    __ok "Selected Rex $slot theme $label"
  else
    __bad "Could not select the Rex $slot theme $label"
    return 1
  fi
}

__import_rex_themes() {
  local failed=0
  __import_rex_theme_file "$REX_THEME_NIGHT_FILE" "Catppuccin Macchiato" "Catppuccin Macchiato" catppuccin-macchiato || failed=1
  __import_rex_theme_file "$REX_THEME_DAY_FILE" "Catppuccin Latte" "Catppuccin Latte" catppuccin-latte || failed=1
  __select_rex_theme dark "Catppuccin Macchiato" "Catppuccin Macchiato" catppuccin-macchiato || failed=1
  __select_rex_theme light "Catppuccin Latte" "Catppuccin Latte" catppuccin-latte || failed=1
  [[ "$failed" -eq 0 ]]
}

# Installs xterm-rex into ~/.terminfo, writes ~/.config/rex/ssh_config, and adds one
# Include line at the top of ~/.ssh/config so remote hosts get xterm-256color.
# Rex writes these because they hold machine paths. Stow must not fold ~/.config/rex,
# or ssh_config would land in this repo.
__setup_rex_terminfo() {
  if rex terminfo status 2>/dev/null | grep -q '^Ready:'; then
    __ok "Rex terminfo is set up"
  elif rex terminfo setup >/dev/null; then
    __ok "Installed Rex terminfo (xterm-rex) and its ssh guard"
  else
    __bad "rex terminfo setup failed"
    return 1
  fi
}

# Points ~/.local/bin/rex at the CLI inside the app. Fails when the app is missing.
__link_rex_cli() {
  [[ -x "$REX_CLI" ]] || return 1
  if [[ -L "$REX_CLI_LINK" ]] && [[ "$(readlink "$REX_CLI_LINK")" == "$REX_CLI" ]]; then
    __ok "rex CLI is linked at $REX_CLI_LINK"
  else
    mkdir -p "$(dirname "$REX_CLI_LINK")"
    ln -sfn "$REX_CLI" "$REX_CLI_LINK"
    __ok "Linked the rex CLI from $REX_APP into $REX_CLI_LINK"
  fi
  hash -r
}

__setup_rex() {
  local failed=0
  if ! __link_rex_cli && ! __have rex; then
    __warn "Rex is not installed. Install $REX_APP, then run: dot rex"
    return 0
  fi
  __apply_rex_settings || failed=1
  __reload_rex_config || failed=1
  __import_rex_themes || failed=1
  __setup_rex_terminfo || failed=1
  [[ "$failed" -eq 0 ]]
}
