# Dotted

Repository and install scripts for dot-files used across multiple systems.  Includes configuration for Emacs, Bash... and Docker images for certain tools.

## Font setup

### VSCode, Konsole, JetBrains, iTerm…

After running the installations, select 'CaskaydiaCove Nerd Font' in each app.

## Macs

### Before

This has to be done by hand first. It opens a dialog.

```shell
xcode-select --install
```

### After

Stuff that maybe needs doing after running install:

* Fzf: To install useful keybindings and fuzzy completion: /usr/local/opt/fzf/install
    * To use fzf in Vim, add the following line to your .vimrc: set rtp+=/usr/local/opt/fzf
* Unbound: sudo brew services start unbound (automatic?)
* [ -f /usr/local/etc/profile.d/autojump.sh ] && . /usr/local/etc/profile.d/autojump.sh

### Optional stuff

E.g. not installed on Y’s machine at least to begin with:

```shell
for x in ack httpie ipcalc sipcalc hub git-delta rbenv unnaturalscrollwheels \
    datamash zotero bluesnooze bats-core; do
    ${brew_prefix}/bin/brew install $x
done
brew tap bats-core/bats-core
brew install bats-assert
brew install bats-support
brew install bats-file
brew install bats-detik
for y in github finicky notunes; do
    ${brew_prefix}/bin/brew install --cask $y
done
```

#### Not yet done on R's machine

* rbenv
* sipcalc

#### Todo when installing for N

* signal
* libreoffice
* libreoffice-language-pack (requires running a subsequent installer)

### Keybindings

Make Home/End work properly… except this doesn’t work…

```shell
# https://stackoverflow.com/a/246128
# script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
# mkdir -p ~/Library/KeyBindings
# cp "${script_dir}/DefaultKeyBinding.dict" ~/Library/KeyBindings
```

## Shell setup

bash and zsh share the same configuration; the rc files are thin wrappers.

| File | Purpose |
| --- | --- |
| `dotfiles/home/shell/os.sh` | OS detection (`OS_CLASS`, `OS_DIST`, `brew_prefix`), also used by `bin/*.sh` |
| `dotfiles/home/shell/env.sh` | Environment variables and `PATH` |
| `dotfiles/home/shell/aliases.sh` | Aliases and functions |
| `dotfiles/home/shell/kube.sh` | Per-shell kubeconfig copy, kubectl aliases and functions |
| `dotfiles/home/shell/tools.sh` | fzf, direnv, completions, window title, prompt |
| `dotfiles/home/bashrc`, `zshrc` | History, key bindings, completion system, zsh plugins |
| `dotfiles/home/starship.toml` | Prompt, linked to `~/.config/starship.toml` |

The prompt is [starship](https://starship.rs), which also works with git repositories
using SHA-256 object names (`git init --object-format=sha256`). Adding another shell
(fish, nushell…) only needs `starship init <shell>` there to get the same prompt.

### Machine-local configuration

`~/.local-config.d` is not in this repo. Files in it are sourced by the rc files:

* `*.rc.sh` (both shells), `*.zsh`, `*.bash`: early, before the shell-specific setup.
* `post/*.rc.sh`, `post/*.zsh`, `post/*.bash`: at the very end, e.g. for `PATH` entries that must come first.
* `install.sh`, `update.sh`: run by `bin/install.sh` and `bin/update.sh`.

Blocks that tools manage themselves (marked `BEGIN … MANAGED BLOCK`, or added by an installer)
stay at the end of `bashrc` / `zshrc`, since the tools re-add them otherwise.

## Upstream sources

* [starship](https://starship.rs)
* [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions), [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
* Fonts
    * Caskaydia Cove Nerd Font
    * Delugia Code
