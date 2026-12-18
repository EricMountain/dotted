# shellcheck shell=bash disable=SC2139
# Aliases and functions, shared by bash and zsh.

# ls / grep ################################################################
if command -v dircolors >/dev/null 2>&1; then
    eval "$(dircolors -b)"
fi
if ls --color=auto -d . >/dev/null 2>&1; then
    alias ls='ls --color=auto' # GNU
else
    alias ls='ls -G' # BSD
fi
alias grep='grep --color=auto'
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

alias R='R --no-save --no-restore'

# Git ######################################################################
# The oh-my-zsh git aliases that are actually used, plus our own.
alias g='git'
alias ga='git add'
alias gc='git commit --verbose'
alias gca='git commit --verbose --all'
alias gcp='git cherry-pick'
alias gcpa='git cherry-pick --abort'
alias gcpc='git cherry-pick --continue'
alias gd='git diff'
alias gf='git fetch'
alias gl='git pull --ff-only'
alias gp='git push'
alias gpf='git push --force-with-lease --force-if-includes'
alias gpo='git push -u origin "$(git branch --show-current)"'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias gss='git status --short'

_gitlog_format='%C(yellow)%h%C(reset) %C(green)%cr%Creset %s%C(bold red)%d%C(white) [%aN]%C(reset)'
alias gls="git log --graph --decorate --date=relative --format='${_gitlog_format}'"
alias gla="git log --graph --decorate --date=relative --format='${_gitlog_format}' --all"
unset _gitlog_format
alias gv='git describe --tags --always --dirty'
alias gwl='git worktree list'
alias gw='git wip'
# Git clean pruned+merged branches
alias gcdb='git checkout master && git fetch --prune --all && git branch --merged | grep -v \* | xargs -r -- git branch -d'
# Commits between two refs
grel() { git log "$1^..$2" --pretty=oneline --graph --decorate --no-merges; }

# git machete
alias gmbc='gl ; git machete slide-out --removed-from-remote && git machete delete-unmanaged' # branch cleanup
alias gmcpr='git machete github create-pr && git machete github anno-prs --with-urls'      # create PR
alias gmra='git machete traverse -yW'                                                       # rebase all
alias gmnb='git machete add -y'                                                              # new branch

# Reminders: these just print a command template ##########################
alias doSshFS='echo sshfs -o transform_symlinks user@machine:/ ~/sshfs_mount/'
alias doScreen='echo ssh -t user@machine screen -D -RR'
alias smtpclient_test='echo gnutls-cli -V --crlf --starttls some_smtp_mailhub --port 587'
alias smtpclient_test2='echo gnutls-cli --crlf --starttls some_smtp_mailhub --port 587 --insecure'
alias dockerlogin='echo curl --insecure --user emountain https://dockerhub.wherever:5000/v2/auth'
alias bashtcp='echo '\''exec 5<>/dev/tcp/myhost.com/80; cat <&5 & printf "GET / HTTP/1.0\r\n\r\n" >&5'\'''

# Misc functions ###########################################################
firefox_mem_usage() {
    ps -Ao pid,pmem,comm | grep Web | grep -v Qt | awk 'BEGIN {a = 0}; {a += $2; print}; END {print a}'
}

# Open ranger, and on exit cd into ranger's last location.
# Bound to Ctrl-O by the rc files.
ranger_cd() {
    local tempfile dir
    tempfile=$(mktemp)
    ranger --choosedir="$tempfile" "${@:-$PWD}" </dev/tty
    if [ -f "$tempfile" ]; then
        dir=$(cat -- "$tempfile")
        [ -n "$dir" ] && [ "$dir" != "$PWD" ] && cd -- "$dir"
    fi
    rm -f -- "$tempfile"
}

# Open VSCode in the current directory. Bound to Ctrl-V by the rc files.
vscode_current_directory() {
    if command -v code-insiders >/dev/null 2>&1; then
        (code-insiders . >/dev/null 2>&1 &)
    else
        (code . >/dev/null 2>&1 &)
    fi
}
