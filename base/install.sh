#!/usr/bin/env bash
# Sets up the desktop: packages and configs. Install Serpantinum first, then
# run this as your normal user.
set -u
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh" || exit 1

PACKAGES=(
    hyprland xdg-desktop-portal-hyprland qt6-wayland dconf
    kitty fish fastfetch btop micro
    flatpak ttf-iosevka-nerd
    noto-fonts noto-fonts-cjk    # characters in the fastfetch cats
)

packages() { from_repos "${PACKAGES[@]}" && install_paru; }

configs() {
    # hyprland.lua loads files that Serpantinum installs
    [[ -f $HOME/.config/hypr/config/variables.lua ]] ||
        { fail "Serpantinum isn't installed. Install it, then run this again."; return; }
    copy_configs "$REPO/base/home"
}

STEPS=(
    "Base packages|packages|on"
    "Configs|configs|on"
)

start
run_menu
