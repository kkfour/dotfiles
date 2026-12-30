#!/usr/bin/env bash
# Sets up the desktop: packages, Serpantinum and configs. Run as your normal user.
set -u
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh" || exit 1

SERPANTINUM_URL="https://raw.githubusercontent.com/ilyamiro/serpantinum/master/install/install.sh"
PACKAGES=(
    hyprland xdg-desktop-portal-hyprland qt6-wayland dconf
    kitty fish fastfetch btop micro
    flatpak
)

packages() { from_repos "${PACKAGES[@]}" && install_paru; }

serpantinum() {
    local script
    script=$(curl -fsSL "$SERPANTINUM_URL") || { fail "Could not download the Serpantinum installer"; return; }
    ask "The Serpantinum installer opens next." \
        "On its last screen choose exit, NOT reboot," \
        "or the rest of this script won't run."
    bash -c "$script"
}

# After Serpantinum, which installs its own versions of some of these files
configs() { copy_configs "$REPO/base/home"; }

STEPS=(
    "Base packages|packages|on"
    "Serpantinum desktop|serpantinum|on"
    "Configs|configs|on"
)

start
run_menu
