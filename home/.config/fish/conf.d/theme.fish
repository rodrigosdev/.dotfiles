# ANSI names, not hex. Rex loads Catppuccin Macchiato in dark mode and
# Catppuccin Latte in light mode, and these names use that palette.
# The Catppuccin Fish port sets Macchiato hex instead. Those values are
# light text, so they disappear on the Latte background.
set -g fish_color_normal normal
set -g fish_color_command magenta
set -g fish_color_param normal
set -g fish_color_keyword red
set -g fish_color_quote green
set -g fish_color_redirection magenta
set -g fish_color_end yellow
set -g fish_color_comment brblack
set -g fish_color_error red
set -g fish_color_gray brblack
set -g fish_color_selection --reverse
set -g fish_color_search_match --reverse
set -g fish_color_option green
set -g fish_color_operator magenta
set -g fish_color_escape yellow
set -g fish_color_autosuggestion brblack
set -g fish_color_cancel red
set -g fish_color_cwd yellow
set -g fish_color_user cyan
set -g fish_color_host magenta
set -g fish_color_host_remote green
set -g fish_color_status red
set -g fish_pager_color_progress brblack
set -g fish_pager_color_prefix magenta
set -g fish_pager_color_completion normal
set -g fish_pager_color_description brblack
