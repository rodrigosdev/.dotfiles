# shellcheck shell=bash
# dot help

cmd_help() {
  cat <<EOF
${BOLD}dot${RESET}  ${MUTED}setup for this machine${RESET}

${BOLD}USAGE${RESET}
  dot <command>

${BOLD}COMMANDS${RESET}
  init        Install Homebrew when it is missing, then packages, the Node.js LTS, links, Fish, Grok, OpenMono, and SSH
  update      Install missing packages, the Node.js LTS, upgrade formulae, relink configs, install OpenMono, set up Rex
  doctor      Check tools, the Node.js default, links, Rex, Git signing, the GitHub signing key, SSH, and OpenMono
  stow        Relink home/ onto ~
  grok        Install Grok with the official installer
  rex         Write Rex app settings, check its config, import Catppuccin Macchiato and Latte, set up terminfo
  ssh         Create the GitHub key, client config, signing files, and upload the signing key
  packages    Show whether each Brewfile package is installed
  link        Symlink dot into ~/.local/bin
  unlink      Remove that symlink
  help        Show this help

${BOLD}OPTIONS${RESET}
  init --skip-ssh    Skip SSH key setup
  -h, --help         Show this help
EOF
}
