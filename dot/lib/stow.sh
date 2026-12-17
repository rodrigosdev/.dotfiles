# shellcheck shell=bash
# Link home/ onto ~ and check those links.

__stow() {
  if ! __have stow; then
    __bad "GNU Stow is not installed"
    return 1
  fi
  # The repo lives in ~/Code, so Stow's default target would be ~/Code.
  # Finder drops .DS_Store files into home/. Git ignores them; Stow needs to as well.
  # --no-folding links files, never whole directories, so files an app writes
  # beside its config (such as ~/.config/rex/ssh_config) stay out of this repo.
  # AGENTS.md and README.md document this repo. They stay out of ~.
  stow -R -v --no-folding --ignore='\.DS_Store' --ignore="$STOW_DOC_IGNORE" \
    -d "$DOTFILES_DIR" -t "$HOME" home || return 1
  __unlink_docs
  __link_codex_skills || return 1
  __link_claude_skills
}

__is_doc() {
  [[ "$1" =~ (^|/)(AGENTS|README)\.md$ ]]
}

# Stow does not remove links for files it now ignores, so drop the ones an
# older dot stow made.
__unlink_docs() {
  local tracked path
  while IFS= read -r tracked; do
    __is_doc "$tracked" || continue
    path="$HOME/${tracked#home/}"
    if [[ -L "$path" && "$(realpath "$path")" == "$DOTFILES_DIR/$tracked" ]]; then
      rm "$path"
      echo "UNLINK: ${tracked#home/}"
    fi
  done < <(git -C "$DOTFILES_DIR" ls-files home)
}

# Codex follows skill directory links but skips Stow's individual SKILL.md
# links. Point one entry beside .system at the original skill directories.
__codex_skills_linked() {
  [[ -L "$CODEX_SKILLS_LINK" && "$CODEX_SKILLS_LINK" -ef "$DOTFILES_DIR/home/.agents/skills" ]]
}

__link_codex_skills() {
  if __codex_skills_linked; then
    return 0
  fi
  if [[ -e "$CODEX_SKILLS_LINK" || -L "$CODEX_SKILLS_LINK" ]]; then
    __bad "Refusing to replace $CODEX_SKILLS_LINK. Move it aside, then run: dot stow"
    return 1
  fi
  mkdir -p "${CODEX_SKILLS_LINK%/*}" || return 1
  ln -s "$DOTFILES_DIR/home/.agents/skills" "$CODEX_SKILLS_LINK" || return 1
  __ok "Linked $CODEX_SKILLS_LINK to the repo's skills"
}

# Skills live once, in home/.agents/skills. Claude Code reads ~/.claude/skills,
# so that path is one directory link to ~/.agents/skills, a real directory
# Stow fills. New skills show up in both places without another link.
__link_claude_skills() {
  local link="$HOME/.claude/skills" target="../.agents/skills"
  if [[ -L "$link" && "$(readlink "$link")" == "$target" ]]; then
    return 0
  fi
  if [[ -L "$link" ]]; then
    rm "$link"
  elif [[ -d "$link" ]]; then
    # Drop links left by older layouts, then the directory if nothing else is in it.
    find "$link" -type l ! -exec test -e {} \; -delete
    find "$link" -name .DS_Store -delete
    find "$link" -depth -type d -empty -delete
    if [[ -e "$link" ]]; then
      __bad "$link has files of its own. Move them into home/.agents/skills, then run: dot stow"
      return 1
    fi
  elif [[ -e "$link" ]]; then
    __bad "$link is a file. Remove it, then run: dot stow"
    return 1
  fi
  mkdir -p "$HOME/.claude"
  ln -s "$target" "$link"
  __ok "Linked $link to ~/.agents/skills"
}

# Each tracked file must be its own symlink. A file under a folded directory
# symlink resolves into the repo too, but it means Stow folded that directory.
__check_link() {
  local path="$1" resolved
  if [[ ! -e "$path" ]]; then
    __bad "Missing $path"
    return 1
  fi
  if [[ ! -L "$path" ]]; then
    __bad "$path is not a symlink. Its directory may be folded. Run: dot stow"
    return 1
  fi
  resolved="$(realpath "$path")"
  case "$resolved" in
    "$DOTFILES_DIR"/*) __ok "$path" ;;
    *) __bad "$path is outside this repo ($resolved)"; return 1 ;;
  esac
}
