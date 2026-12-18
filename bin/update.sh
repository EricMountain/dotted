#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."
. dotfiles/home/shell/os.sh

# zsh plugins ##############################################################
for x in ~/.local/share/zsh/plugins/*/; do
    [ -d "${x}.git" ] && git -C "$x" pull --ff-only
done

# Packages #################################################################
case ${OS_DIST} in
Apple)
    brew update && brew upgrade && brew upgrade --cask
    ;;
*)
    # starship from the upstream installer (distro packages update themselves)
    if [ -x ~/.local/bin/starship ]; then
        curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin
    fi
    ;;
esac

# Local ####################################################################
if [ -x ~/.local-config.d/update.sh ]; then
    ~/.local-config.d/update.sh
fi
