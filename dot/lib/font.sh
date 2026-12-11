# shellcheck shell=bash
# OpenMono and OpenMono Nerd in ~/Library/Fonts.

__font_present() {
  local name="$1"
  [[ -f "$HOME/Library/Fonts/$name" || -f "/Library/Fonts/$name" ]]
}

# Rex uses OpenMono Nerd. Editors use the plain OpenMono family.
# Doctor checks these eight. The installer also copies the other OpenMono widths.
__openmono_faces() {
  printf '%s\n' \
    OpenMonoNerd-Regular.ttf \
    OpenMonoNerd-Bold.ttf \
    OpenMonoNerd-Italic.ttf \
    OpenMonoNerd-BoldItalic.ttf \
    OpenMono-Regular.ttf \
    OpenMono-Bold.ttf \
    OpenMono-Italic.ttf \
    OpenMono-BoldItalic.ttf
}

# The asset name stays the same across releases, so /releases/latest is enough.
# OpenMonoAll has OpenMono, OpenMono Nerd, and OpenMono Kinky, each as TTF and WOFF2.
__openmono_release_zip_url() {
  printf '%s\n' 'https://github.com/anomalyco/openmono/releases/latest/download/OpenMonoAll.zip'
}

# Ioskeley Mono from the earlier installer.
__openmono_remove_ioskeley() {
  local path removed=0
  for path in "$HOME/Library/Fonts"/IoskeleyMono*.ttf; do
    [[ -f "$path" ]] || continue
    rm -f "$path"
    removed=$((removed + 1))
  done
  if [[ "$removed" -gt 0 ]]; then
    __info "Removed $removed Ioskeley Mono face(s)"
  fi
}

# Copies OpenMono and OpenMono Nerd TTFs into ~/Library/Fonts.
# Skips the download when the eight faces are already installed.
# WOFF2 files and OpenMono Kinky stay in the archive.
# Removes Ioskeley Mono once the OpenMono faces are present.
__install_openmono() {
  local face ready=1 dest url tmp
  while IFS= read -r face; do
    if ! __font_present "$face"; then
      ready=0
    fi
  done < <(__openmono_faces)
  if [[ "$ready" -eq 1 ]]; then
    while IFS= read -r face; do
      __ok "$face"
    done < <(__openmono_faces)
    __openmono_remove_ioskeley
    return 0
  fi
  if ! __have curl || ! __have unzip; then
    __bad "curl and unzip are required to install OpenMono"
    return 1
  fi
  dest="$HOME/Library/Fonts"
  mkdir -p "$dest"
  url="$(__openmono_release_zip_url)"
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/openmono.XXXXXX")"
  __info "Downloading OpenMono from $url"
  if ! curl -fsSL -o "$tmp/openmono.zip" "$url"; then
    __bad "Could not download OpenMono"
    rm -rf "$tmp"
    return 1
  fi
  # Desktop TTFs. The archive also has WOFF2 and OpenMono Kinky.
  if ! unzip -q -o -j "$tmp/openmono.zip" \
    'OpenMono-*/ttf/OpenMono-*.ttf' \
    'OpenMonoNerd-*/ttf/OpenMonoNerd-*.ttf' \
    -d "$dest"; then
    __bad "Could not install OpenMono"
    rm -rf "$tmp"
    return 1
  fi
  rm -rf "$tmp"
  ready=1
  while IFS= read -r face; do
    if __font_present "$face"; then
      __ok "$face"
    else
      __bad "$face is not installed"
      ready=0
    fi
  done < <(__openmono_faces)
  if [[ "$ready" -eq 1 ]]; then
    __openmono_remove_ioskeley
  fi
  [[ "$ready" -eq 1 ]]
}
