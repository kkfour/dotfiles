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
    imagemagick    # tints the fastfetch pictures
)

packages() {
    # btop needs this to show AMD graphics cards (0x1002 is AMD's vendor ID)
    ! grep -qs 0x1002 /sys/class/drm/card*/device/vendor || PACKAGES+=(rocm-smi-lib)
    from_repos "${PACKAGES[@]}" && install_paru
}

configs() {
    # hyprland.lua loads files that Serpantinum installs
    [[ -f $HOME/.config/hypr/config/variables.lua ]] ||
        { fail "Serpantinum isn't installed. Install it, then run this again."; return; }
    copy_configs "$REPO/base/home"
}

# ly replaces the current login manager from the next boot; the old one stays installed
login_manager() {
    local state="${XDG_STATE_HOME:-$HOME/.local/state}/serpantinum/version" old
    from_repos ly && sudo systemctl enable ly@tty1.service || return
    old=$(readlink /etc/systemd/system/display-manager.service)
    [[ -z $old ]] || sudo systemctl disable "$(basename "$old")" || return
    sudo systemctl disable getty@tty1.service || return
    # Serpantinum updates turn SDDM back on unless its saved choice is off
    [[ ! -f $state ]] || sed -i 's/^OPT_SDDM=.*/OPT_SDDM="false"/' "$state"
}

STEPS=(
    "Base packages|packages|on"
    "Configs|configs|on"
    "Login manager (ly)|login_manager|on"
)

start
run_menu
