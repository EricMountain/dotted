# shellcheck shell=bash
# OS detection, shared by the shell rc files and bin/install.sh / bin/update.sh.
# Sets OS_CLASS (Linux|Darwin|Unknown), OS_DIST (Ubuntu|ArchLinux|Fedora|Apple|Unknown)
# and, on macOS, brew_prefix. Never exits: an unknown OS must not kill a shell.

OS_CLASS=Unknown
OS_DIST=Unknown
brew_prefix=

if [ "$(uname)" = "Darwin" ]; then
    OS_CLASS=Darwin
    OS_DIST=Apple
    if [ "$(uname -m)" = "x86_64" ]; then
        brew_prefix=/usr/local
    else
        brew_prefix=/opt/homebrew
    fi
elif [ -r /etc/os-release ]; then
    OS_CLASS=Linux
    case "$(. /etc/os-release && echo "$ID")" in
    ubuntu) OS_DIST=Ubuntu ;;
    arch) OS_DIST=ArchLinux ;;
    fedora) OS_DIST=Fedora ;;
    esac
fi

export OS_CLASS OS_DIST
