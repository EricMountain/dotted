#!/bin/bash

set -euo pipefail

# OS detection ############################################################
cd "$(dirname "$0")/.."
. dotfiles/home/shell/os.sh
if [ "${OS_DIST}" = "Unknown" ]; then
    echo Unknown OS/distribution.
    exit 1
fi

# Packages #################################################################
case ${OS_DIST} in
Ubuntu)
    sudo apt-get install -y ranger zsh
    ;;
ArchLinux)
    sudo pacman -S --needed ranger zsh starship ttf-cascadia-code-nerd
    ;;
Fedora)
    sudo dnf install -y ranger zsh
    ;;
Apple) ;; # Homebrew packages are installed further down
esac

# Prompt: starship (brew on Mac, pacman on Arch, upstream installer elsewhere)
if [ "${OS_DIST}" != "Apple" ] && ! command -v starship >/dev/null 2>&1; then
    mkdir -p ~/.local/bin
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin
fi

# zsh plugins ##############################################################
zsh_plugins=~/.local/share/zsh/plugins
mkdir -p "${zsh_plugins}"
for x in zsh-syntax-highlighting zsh-autosuggestions; do
    if [ ! -d "${zsh_plugins}/${x}" ]; then
        git clone --depth 1 "https://github.com/zsh-users/${x}" "${zsh_plugins}/${x}"
    fi
done

# Fuzzy matching ###########################################################
if [ ! -d ~/.fzf ]; then
    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
    ~/.fzf/install --key-bindings --completion --no-update-rc
fi

# MacOS ####################################################################
if [ "${OS_DIST}" = "Apple" ]; then
    export HOMEBREW_NO_ASK=1

    if [[ ! -x ${brew_prefix}/bin/brew ]]; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi

    for x in bash git watch autojump wget coreutils gnu-sed tmux fzf jq python virtualenv ncdu parallel \
        zsh findutils gcc make gpg2 pinentry bat gnu-tar gnu-time grep tree yq direnv pyenv java awscli \
        1password-cli age starship bash-completion@2 ranger; do
        "${brew_prefix}/bin/brew" install "$x"
    done

    for y in iterm2 gimp font-caskaydia-cove-nerd-font; do
        "${brew_prefix}/bin/brew" install --cask "$y"
    done

    # GNU coreutils are needed below (ln --backup)
    export PATH="${brew_prefix}/opt/coreutils/libexec/gnubin:$PATH"
fi

# Links ####################################################################
home_dir="$(pwd)/dotfiles/home"
link() { [[ -L "$2" ]] || ln --backup -s "${home_dir}/$1" "$2"; }
mkdir -p ~/.config
link bashrc ~/.bashrc
link bash_profile ~/.bash_profile
link zshrc ~/.zshrc
link starship.toml ~/.config/starship.toml
link emacs ~/.emacs
link toprc ~/.toprc

# Clean up links left over from the powerlevel10k setup
if [[ -L ~/.p10k.zsh && ! -e ~/.p10k.zsh ]]; then
    rm -f ~/.p10k.zsh
fi

# Git ######################################################################
git config --global rebase.autosquash true
git config --global merge.ff only
git config --global pull.ff only
git config --global diff.colorMoved dimmed-zebra
git config --global diff.colorMovedWS no
git config --global diff.wsErrorHighlight all
git config --global core.quotepath off

# Local ####################################################################
if [ -x ~/.local-config.d/install.sh ]; then
    ~/.local-config.d/install.sh
fi

