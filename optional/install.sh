#!/usr/bin/env bash
# Installs extra apps and their themes. Run base/install.sh first.
set -u
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh" || exit 1

HOME_FILES="$REPO/optional/home"
THEMES=".config/serpantinum/matugen/apps"    # app themes for Serpantinum
MY_APPS="$REPO/optional/my-apps.sh"
MILLENNIUM_THEME_ID="ipYjqODds05KMcvh7QJn"

launch() { setsid -f "$@" </dev/null >/dev/null 2>&1; }
quit()   { local p; for p in "$@"; do pkill -x "$p"; done; sleep 3; }

vesktop() {
    install_paru && from_aur vesktop-bin && copy_configs "$HOME_FILES" "$THEMES/vesktop"
}

zen_browser() {
    install_paru && from_aur zen-browser-bin || return
    # make Serpantinum's browser shortcut open Zen
    local keybinds="$HOME/.config/hypr/config/keybinds.lua"
    [[ ! -f $keybinds ]] || sed -i 's/\bfirefox\b/zen-browser/g' "$keybinds"
}

steam_millennium() {
    pacman -Si steam >/dev/null 2>&1 ||
        { fail "Steam not found: turn on [multilib] in /etc/pacman.conf"; return; }
    # no --noconfirm: pacman may ask which graphics driver to use, and its default can be wrong
    sudo pacman -S --needed steam || return
    launch steam    # first launch creates Steam's files
    ask "Log in to Steam in the window that just opened."
    quit steam steamwebhelper

    install_paru && from_aur millennium-bin && copy_configs "$HOME_FILES" "$THEMES/millennium" || return
    launch steam
    ask "Install the Millennium theme:" \
        "1. Steam menu > Millennium > Themes > Install a theme" \
        "2. Enter theme ID: $MILLENNIUM_THEME_ID" \
        "3. Enable Material-Theme, open its settings (drop-down on the right)" \
        "4. Set \"Color\" to \"Matugen\""
    quit steam steamwebhelper
}

spotify_spicetify() {
    install_paru && from_aur spotify spicetify-bin || return
    launch spotify  # first launch creates Spotify's files
    ask "Log in to Spotify in the window that just opened."
    quit spotify

    copy_configs "$HOME_FILES" .config/spicetify "$THEMES/spicetify" || return
    # Spicetify patches Spotify in place
    sudo chmod a+wr /opt/spotify && sudo chmod -R a+wr /opt/spotify/Apps || return
    spicetify config current_theme text color_scheme matugen extensions flatBackgrounds.js &&
        spicetify backup apply -n
}

amd_gpu()  { from_repos rocm-smi-lib; }
monitors() { copy_configs "$HOME_FILES" .config/hypr/config/monitors.lua; }
my_apps()  { bash "$MY_APPS"; }

STEPS=(
    "Vesktop|vesktop|off"
    "Zen Browser|zen_browser|off"
    "Steam & Millennium|steam_millennium|off"
    "Spotify & Spicetify|spotify_spicetify|off"
    "AMD GPU stats in btop|amd_gpu|off"
    "My monitor layout (DP-2 + iPad)|monitors|off"
)
[[ ! -f $MY_APPS ]] || STEPS+=("My apps|my_apps|off")

start
note "Apps: turn on their theming in Serpantinum settings afterwards."
run_menu
