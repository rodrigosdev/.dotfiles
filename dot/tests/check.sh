#!/usr/bin/env bash
# Checks CLI dispatch and skill links, that Fish carries both Catppuccin
# syntax palettes, and that Starship and Lazygit stay on terminal color names.
set -euo pipefail

root="$(cd "$(dirname "$(realpath "$0")")/../.." && pwd)"
cd "$root"

fail=0
bad() {
  printf '✗ %s\n' "$1" >&2
  fail=1
}

while IFS= read -r file; do
  if ! bash -n "$file"; then
    bad "bash -n failed: $file"
  fi
done < <(find dot -type f \( -name '*.sh' -o -path 'dot/bin/dot' \))

if [[ ! -x dot/bin/dot ]]; then
  bad "dot/bin/dot is not executable"
fi
if [[ -f dot ]]; then
  bad "a file named dot sits beside the dot directory"
fi

help_text="$(dot/bin/dot help)"
if ! printf '%s\n' "$help_text" | grep -q 'Catppuccin Macchiato and Latte'; then
  bad "help does not name the Catppuccin themes"
fi
if printf '%s\n' "$help_text" | grep -q 'Grok Night'; then
  bad "help still names Grok Night"
fi
for cmd in init update doctor stow grok rex ssh packages link unlink help; do
  if ! printf '%s\n' "$help_text" | grep -q "^  ${cmd} "; then
    bad "help is missing ${cmd}"
  fi
done
if dot/bin/dot not-a-command >/dev/null 2>&1; then
  bad "an unknown command exited 0"
fi

if command -v stow >/dev/null 2>&1; then
  test_home="$(mktemp -d)"
  trap 'rm -rf "$test_home"' EXIT
  skills="$test_home/.codex/skills"
  mkdir -p "$skills/.system"
  touch "$skills/.system/keep"
  for run in 1 2; do
    HOME="$test_home" CODEX_HOME="" dot/bin/dot stow >"$test_home/stow.log" 2>&1 || {
      cat "$test_home/stow.log" >&2
      bad "dot stow failed on run $run"
    }
    [[ -L "$skills/dotfiles" && "$skills/dotfiles" -ef home/.agents/skills ]] || bad "Codex needs a link to the original skills directory"
    [[ -f "$skills/.system/keep" ]] || bad "dot stow removed a Codex system skill"
    [[ -L "$test_home/.agents/skills/create-pr/SKILL.md" ]] || bad "Stow did not link individual skill files"
  done

  other="$test_home/other-codex"
  mkdir -p "$other/skills/dotfiles"
  touch "$other/skills/dotfiles/keep"
  if HOME="$test_home" CODEX_HOME="$other" dot/bin/dot stow >/dev/null 2>&1; then
    bad "dot stow accepted a conflicting Codex skills directory"
  fi
  [[ -f "$other/skills/dotfiles/keep" ]] || bad "dot stow replaced a user's Codex skills"
fi

macchiato="home/.config/rex/themes/catppuccin-macchiato"
latte="home/.config/rex/themes/catppuccin-latte"
grep -q 'background = #24273a' "$macchiato" || bad "Macchiato background is not #24273a"
grep -q 'foreground = #cad3f5' "$macchiato" || bad "Macchiato foreground is not #cad3f5"
grep -q 'palette = 1=#ed8796' "$macchiato" || bad "Macchiato red is not #ed8796"
grep -q 'background = #eff1f5' "$latte" || bad "Latte background is not #eff1f5"
grep -q 'foreground = #4c4f69' "$latte" || bad "Latte foreground is not #4c4f69"
grep -q 'palette = 1=#d20f39' "$latte" || bad "Latte red is not #d20f39"

for theme in "$macchiato" "$latte"; do
  if grep -E '^(palette|background|foreground|cursor-color|cursor-text|selection-background|selection-foreground) ' "$theme" | grep -vq '#'; then
    bad "${theme} has a color with no #"
  fi
done

theme_fish="home/.config/fish/conf.d/theme.fish"
grep -q 'c6a0f6' "$theme_fish" || bad "Fish dark command color is not Macchiato mauve"
grep -q '8839ef' "$theme_fish" || bad "Fish light command color is not Latte mauve"
grep -q 'cad3f5' "$theme_fish" || bad "Fish dark normal color is not Macchiato text"
grep -q '4c4f69' "$theme_fish" || bad "Fish light normal color is not Latte text"

# Hex here would pin one flavor. Fish carries both palettes in theme.fish.
for config in \
  home/.config/starship.toml \
  home/.config/lazygit/config.yml
do
  if grep -qE '#[0-9a-fA-F]{6}' "$config"; then
    bad "${config} hardcodes a hex color"
  fi
done

# The audit log and this check itself name the old themes.
if git grep -n -E 'grok-night|grok-day|Grok Night|Grok Day' -- . ':!home/.agents' ':!.audit' ':!dot/tests/check.sh' >&2; then
  bad "old Rex theme names are still in the repo"
fi

if command -v shellcheck >/dev/null 2>&1; then
  # SC2088 flags the literal '~/.ssh/...' strings doctor compares to git config.
  if ! shellcheck -x -e SC2088 dot/bin/dot dot/lib/*.sh dot/commands/*.sh; then
    bad "shellcheck failed"
  fi
fi

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi
printf 'check passed\n'
