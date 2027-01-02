#!/usr/bin/env bash
# Sets up my terminal and configs on any desktop, mainly KDE Plasma. Leaves out
# Hyprland, Serpantinum and ly. Run it as your normal user.
set -u
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh" || exit 1

configs() {
    copy_configs "$REPO/base/home" .config/{btop,fastfetch,fish,kitty,micro} || return
    ! has_serpantinum || return 0
    # default colours, and a title bar to move and close windows with
    sed -i -e '/^include themes\/serpantinum.conf/d' \
        -e 's/^hide_window_decorations .*/hide_window_decorations no/' "$HOME/.config/kitty/kitty.conf" &&
        sed -i 's/^color_theme = .*/color_theme = "Default"/' "$HOME/.config/btop/btop.conf"
}

STEPS=(
    "Base packages|common_packages|on"
    "Configs|configs|on"
)

start
run_menu
