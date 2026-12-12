# Catppuccin syntax colors. Dark values match
# https://github.com/dmmulroy/.dotfiles home/.config/fish/conf.d/catppuccin_macchiato_theme.fish
# Light values are the same roles in Catppuccin Latte.
# Fish sets fish_terminal_color_theme from the terminal background.
function __catppuccin_fish_colors --on-variable fish_terminal_color_theme
    if test "$fish_terminal_color_theme" = light
        set -g fish_color_normal 4c4f69
        set -g fish_color_command 8839ef
        set -g fish_color_param dd7878
        set -g fish_color_keyword d20f39
        set -g fish_color_quote 40a02b
        set -g fish_color_redirection ea76cb
        set -g fish_color_end fe640b
        set -g fish_color_comment 8c8fa1
        set -g fish_color_error d20f39
        set -g fish_color_gray 9ca0b0
        set -g fish_color_selection --background=ccd0da
        set -g fish_color_search_match --background=ccd0da
        set -g fish_color_option 40a02b
        set -g fish_color_operator ea76cb
        set -g fish_color_escape e64553
        set -g fish_color_autosuggestion 9ca0b0
        set -g fish_color_cancel d20f39
        set -g fish_color_cwd df8e1d
        set -g fish_color_user 179299
        set -g fish_color_host 1e66f5
        set -g fish_color_host_remote 40a02b
        set -g fish_color_status d20f39
        set -g fish_pager_color_progress 9ca0b0
        set -g fish_pager_color_prefix ea76cb
        set -g fish_pager_color_completion 4c4f69
        set -g fish_pager_color_description 9ca0b0
    else
        set -g fish_color_normal cad3f5
        set -g fish_color_command c6a0f6
        set -g fish_color_param f0c6c6
        set -g fish_color_keyword ed8796
        set -g fish_color_quote a6da95
        set -g fish_color_redirection f5bde6
        set -g fish_color_end f5a97f
        set -g fish_color_comment 8087a2
        set -g fish_color_error ed8796
        set -g fish_color_gray 6e738d
        set -g fish_color_selection --background=363a4f
        set -g fish_color_search_match --background=363a4f
        set -g fish_color_option a6da95
        set -g fish_color_operator f5bde6
        set -g fish_color_escape ee99a0
        set -g fish_color_autosuggestion 6e738d
        set -g fish_color_cancel ed8796
        set -g fish_color_cwd eed49f
        set -g fish_color_user 8bd5ca
        set -g fish_color_host 8aadf4
        set -g fish_color_host_remote a6da95
        set -g fish_color_status ed8796
        set -g fish_pager_color_progress 6e738d
        set -g fish_pager_color_prefix f5bde6
        set -g fish_pager_color_completion cad3f5
        set -g fish_pager_color_description 6e738d
    end
end

__catppuccin_fish_colors
