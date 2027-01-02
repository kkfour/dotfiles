# Shared by the base, universal and optional installs.
# shellcheck shell=bash

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Looks ------------------------------------------------------------------
# menu: white labels, with the arrow and ticks in the logo's colour (2)
export GUM_CHOOSE_CURSOR_FOREGROUND=2 GUM_CHOOSE_SELECTED_FOREGROUND=2 \
    GUM_CHOOSE_ITEM_FOREGROUND=15 \
    GUM_CHOOSE_SELECTED_PREFIX=$'✓ \e[97m' GUM_CHOOSE_CURSOR_PREFIX=$'• \e[97m' \
    GUM_CONFIRM_PROMPT_FOREGROUND=15 GUM_CONFIRM_SELECTED_BACKGROUND=2 GUM_CONFIRM_SELECTED_FOREGROUND=0
heading() { gum style --bold --foreground 2 "==> $*"; }
note()    { gum style --foreground 8 "$*"; }
fail()    { gum style --foreground 1 "$*" >&2; return 1; }
# ask <line>...: show instructions in a box and wait for Enter
ask()     { gum style --border normal --border-foreground 5 --padding "0 1" "$@"; read -rp "Press Enter to continue… " _; }

# --- Packages ---------------------------------------------------------------
from_repos() { sudo pacman -S --needed --noconfirm "$@"; }
from_aur()   { paru -S --needed --noconfirm "$@"; }

install_paru() {
    command -v paru >/dev/null && return
    # CachyOS has paru in its repos; plain Arch has to build it
    if pacman -Si paru >/dev/null 2>&1; then from_repos paru; return; fi
    from_repos git base-devel || return
    local build status=0
    build=$(mktemp -d) || return
    git clone --depth 1 https://aur.archlinux.org/paru.git "$build/paru" &&
        (cd "$build/paru" && makepkg -si --noconfirm) || status=1
    rm -rf "$build"
    return "$status"
}

# what every desktop gets; pass more packages to install them as well
common_packages() {
    local packages=(
        kitty fish fastfetch btop micro
        flatpak ttf-iosevka-nerd
        imagemagick    # tints the fastfetch pictures
    )
    # btop needs this to show AMD graphics cards (0x1002 is AMD's vendor ID)
    ! grep -qs 0x1002 /sys/class/drm/card*/device/vendor || packages+=(rocm-smi-lib)
    from_repos "${packages[@]}" "$@" && install_paru
}

# app themes get their colours from Serpantinum, so without it they are skipped
has_serpantinum() { [[ -d $HOME/.local/share/serpantinum/current ]]; }

# --- Configs ----------------------------------------------------------------
# copy_configs <folder> [path]...: copy a saved home folder, or just some paths
# in it, over $HOME. Replaces files that differ, without a backup.
copy_configs() {
    local src=$1 list f; shift
    (( $# )) || set -- .
    list=$(mktemp) || return
    if ! (cd "$src" && find "$@" ! -type d -print0) >"$list"; then
        rm -f "$list"; fail "Configs not found in $src"; return
    fi
    while IFS= read -r -d '' f; do
        f=${f#./}
        cmp -s "$src/$f" "$HOME/$f" && continue
        mkdir -p "$(dirname "$HOME/$f")" && cp --remove-destination "$src/$f" "$HOME/$f" ||
            { rm -f "$list"; fail "Could not copy ~/$f"; return; }
    done <"$list"
    rm -f "$list"
}

# --- Start ------------------------------------------------------------------
start() {
    [[ $EUID -ne 0 ]] || { echo "Do not run this script as root."; exit 1; }
    command -v pacman >/dev/null || { echo "This script needs Arch or an Arch-based distro."; exit 1; }
    sudo -v || exit 1
    # keep sudo unlocked while long steps run
    while sleep 50; do sudo -n true; done 2>/dev/null &
    SUDO_LOOP=$!
    trap 'kill "$SUDO_LOOP" 2>/dev/null' EXIT
    # the full update is for a package list too old to download gum from
    command -v gum >/dev/null || from_repos gum || sudo pacman -Syu --needed --noconfirm gum || exit 1
    clear
    gum style --foreground 2 "$(<"$REPO/assets/logo.txt")"
}

# --- Menu -------------------------------------------------------------------
# run_menu: pick from STEPS and run the choices in order.
# STEPS entries are "label|function|on" or "label|function|off".
run_menu() {
    local step label func state selected="" began name
    local labels=() chosen=() results=()
    declare -A funcs=()
    for step in "${STEPS[@]}"; do
        IFS='|' read -r label func state <<<"$step"
        labels+=("$label"); funcs[$label]=$func
        [[ $state != on ]] || selected+="${selected:+,}$label"
    done

    mapfile -t chosen < <(gum choose --no-limit --header "" --height "${#labels[@]}" \
        --selected "$selected" "${labels[@]}")
    [[ -n ${chosen[*]} ]] || { echo "Nothing selected."; exit 0; }
    printf '  · %s\n' "${chosen[@]}"
    gum confirm "Install these?" || exit 0

    began=$SECONDS
    heading "Updating system"
    sudo pacman -Syu --noconfirm || { fail "System update failed, stopping."; exit 1; }

    for name in "${chosen[@]}"; do
        heading "$name"
        if "${funcs[$name]}"; then results+=("✓ $name"); else results+=("✗ $name"); fi
    done

    echo
    printf '%s\n' "${results[@]}"
    echo "Finished in $(( (SECONDS - began) / 60 ))m $(( (SECONDS - began) % 60 ))s."
    [[ ${results[*]} != *✗* ]] || echo "Some steps failed; scroll up for their output."
    if gum confirm "Reboot now?"; then systemctl reboot; fi
}
