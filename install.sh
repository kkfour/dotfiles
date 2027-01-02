#!/usr/bin/env bash
# Downloads or updates ~/dotfiles, installs Serpantinum if it's missing, then
# opens the base menu. With "universal" it skips Serpantinum and opens the
# universal menu instead. Safe to run again.
set -euo pipefail

# in a function, so bash has read it all before anything runs
main() {
    local repo="$HOME/dotfiles" menu=base
    [[ ${1:-} != universal ]] || menu=universal
    local state="${XDG_STATE_HOME:-$HOME/.local/state}/serpantinum/version"
    [[ $EUID -ne 0 ]] || { echo "Do not run this script as root."; exit 1; }

    command -v git >/dev/null || sudo pacman -Syu --needed --noconfirm git
    if [[ -d $repo ]]; then
        git -C "$repo" pull --ff-only
    else
        git clone https://github.com/kkfour/dotfiles "$repo"
    fi
    [[ $menu == universal || -f $state ]] || curl -fsSL https://install.serpantinum.dev | bash
    # with "curl | bash" the menu has to read the keyboard, not the download
    bash "$repo/$menu/install.sh" </dev/tty
}

main "$@"
exit
