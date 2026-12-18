# shellcheck shell=bash
# Environment and PATH, shared by bash and zsh. Must stay compatible with both
# (including macOS' /bin/bash 3.2). Expects DOTTED_SHELL and DOTTED_DIR to be set.

# PATH helpers: add a directory only if it exists, without creating duplicates.
_path_remove() {
    PATH=":${PATH}:"
    PATH="${PATH//:$1:/:}"
    PATH="${PATH#:}"
    PATH="${PATH%:}"
}
path_prepend() { [ -d "$1" ] || return 0; _path_remove "$1"; PATH="$1${PATH:+:$PATH}"; }
path_append() { [ -d "$1" ] || return 0; _path_remove "$1"; PATH="${PATH:+$PATH:}$1"; }

# macOS: Homebrew, with GNU tools taking precedence over the BSD ones ######
if [ "${OS_DIST}" = "Apple" ]; then
    _dotted_brew_paths() {
        [ -n "$ZSH_VERSION" ] && setopt local_options null_glob
        local x
        for x in "${brew_prefix}"/opt/gnu-* "${brew_prefix}/opt/make" "${brew_prefix}/opt/grep" \
            "${brew_prefix}/opt/findutils" "${brew_prefix}/opt/coreutils"; do
            path_prepend "${x}/libexec/gnubin"
        done
    }
    path_prepend "${brew_prefix}/sbin"
    path_prepend "${brew_prefix}/bin"
    _dotted_brew_paths
    unset -f _dotted_brew_paths

    export HOMEBREW_NO_ASK=1
    export BATS_LIB_PATH="${brew_prefix}/lib"
    [ "${USER}" = "eric" ] && export LANG=en_GB.UTF-8
fi

# Linux: GnuPG agent as SSH agent, French regional settings ################
if [ "${OS_CLASS}" = "Linux" ]; then
    # https://wiki.archlinux.org/index.php/GnuPG#SSH_agent
    unset SSH_AGENT_PID
    export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-${XDG_RUNTIME_DIR}/gnupg/S.gpg-agent.ssh}"

    for _v in LC_NUMERIC LC_TIME LC_MONETARY LC_PAPER LC_NAME LC_ADDRESS \
        LC_TELEPHONE LC_MEASUREMENT LC_IDENTIFICATION; do
        export "${_v}=fr_FR.UTF-8"
    done
    unset _v
    export PAPERSIZE=a4
fi

# User directories ##########################################################
for _d in ~/.go/bin /opt/homebrew/opt/llvm/bin /opt/homebrew/opt/openjdk/bin \
    ~/.ms-vscode/VSCode-linux-x64 ~/.local/bin; do
    path_prepend "$_d"
done
for _d in ~/bin ~/.ghcup/bin ~/.global_npm/bin; do
    path_append "$_d"
done
unset _d
export PATH

# Language toolchains #######################################################
[ -r ~/.cargo/env ] && . ~/.cargo/env
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - --no-rehash "${DOTTED_SHELL}")" # run `pyenv rehash` after installs
# RVM must be loaded as a function
[ -s ~/.rvm/scripts/rvm ] && . ~/.rvm/scripts/rvm

# General settings ##########################################################
export EDITOR=vim
export LESS=-FRX
export GPG_TTY="$(tty)" # required for pinentry
# Avoid op reporting "No accounts configured for use with 1Password CLI"
export OP_BIOMETRIC_UNLOCK_ENABLED=true

[ -z "$TMPDIR" ] && export TMPDIR="/tmp/$USER"
[ -d "$TMPDIR" ] || mkdir -m 700 "$TMPDIR"
