# shellcheck shell=bash
# Interactive tool integrations and the prompt, shared by bash and zsh.
# Sourced after the shell-specific completion setup. Expects DOTTED_SHELL.

# Fuzzy finder (key bindings + completion)
[ -f ~/.fzf."${DOTTED_SHELL}" ] && . ~/.fzf."${DOTTED_SHELL}"

# direnv
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook "${DOTTED_SHELL}")"

# Docker Desktop
[ -f ~/.docker/init-"${DOTTED_SHELL}".sh ] && . ~/.docker/init-"${DOTTED_SHELL}".sh

# Extra completions
command -v ddtool >/dev/null 2>&1 && eval "$(ddtool completion "${DOTTED_SHELL}" 2>/dev/null)"

# macOS key remapping: Right-Command (e7) --> Delete (4c)
# See key table: https://developer.apple.com/library/archive/technotes/tn2450/_index.html
if [ "${OS_DIST}" = "Apple" ]; then
    hidutil property --set '{"UserKeyMapping":
        [{"HIDKeyboardModifierMappingSrc":0x7000000e7,
          "HIDKeyboardModifierMappingDst":0x70000004c}]
    }' >/dev/null
fi

# Window title: user@host: dir #############################################
_dotted_set_title() {
    case "$TERM" in
    xterm* | rxvt* | screen* | tmux* | alacritty | wezterm)
        local dir="${PWD/#$HOME/~}"
        printf '\033]0;%s@%s: %s\007' "$USER" "${HOSTNAME%%.*}" "$dir"
        ;;
    esac
}

# Prompt: starship, configured by ~/.config/starship.toml ##################
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init "${DOTTED_SHELL}")"
    if [ -n "$ZSH_VERSION" ]; then
        precmd_functions+=(_dotted_set_title)
    else
        # bash: starship runs this before every prompt
        starship_precmd_user_func=_dotted_prompt_hook
    fi
else
    # Minimal fallback until starship is installed
    if [ -n "$ZSH_VERSION" ]; then
        PROMPT=$'\n%F{cyan}%n@%m%f %F{blue}%~%f\n%(?.%F{green}.%F{red})$%f '
        precmd_functions+=(_dotted_set_title)
    else
        PS1='\n\[\e[36m\]\u@\h\[\e[0m\] \[\e[34m\]\w\[\e[0m\]\n\$ '
        PROMPT_COMMAND=_dotted_prompt_hook
    fi
fi
