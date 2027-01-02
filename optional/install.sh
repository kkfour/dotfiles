#!/usr/bin/env bash
# Installs extra apps and their themes. Run base/install.sh first.
set -u
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh" || exit 1

HOME_FILES="$REPO/optional/home"
MILLENNIUM_THEME_ID="ipYjqODds05KMcvh7QJn"

launch() { setsid -f "$@" </dev/null >/dev/null 2>&1; }
quit()   { local p; for p in "$@"; do pkill -x "$p"; done; sleep 3; }

# Serpantinum only loads new app themes from its own folder, and every update
# replaces that, so they have to be copied again afterwards
theme_app() {
    local apps="$HOME/.local/share/serpantinum/current/src/assets/matugen/apps"
    [[ -d $apps ]] || { fail "Serpantinum's app folder not found: $apps"; return; }
    cp -r "$REPO/assets/serpantinum-apps/$1" "$apps/"
}

vesktop() {
    install_paru && from_aur vesktop-bin && theme_app vesktop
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

    install_paru && from_aur millennium-bin && theme_app millennium || return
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

    copy_configs "$HOME_FILES" .config/spicetify && theme_app spicetify || return
    # Spicetify patches Spotify in place
    sudo chmod a+wr /opt/spotify && sudo chmod -R a+wr /opt/spotify/Apps || return
    spicetify config current_theme text color_scheme matugen extensions flatBackgrounds.js &&
        spicetify backup apply -n
}

amd_gpu()  { from_repos rocm-smi-lib; }
monitors() { copy_configs "$HOME_FILES" .config/hypr/config/monitors.lua; }
wallpapers() { copy_configs "$HOME_FILES" Pictures/Wallpapers; }
pfps()       { copy_configs "$HOME_FILES" Pictures/pfps; }

from_flathub() {
    from_repos flatpak &&
        sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo &&
        sudo flatpak install -y --noninteractive flathub "$@"
}

obsidian()       { from_repos obsidian; }
blender()        { from_repos blender; }
claude_desktop() { install_paru && from_aur claude-desktop; }
sober()          { from_flathub org.vinegarhq.Sober; }
upscayl()        { from_flathub org.upscayl.Upscayl; }

STEPS=(
    "Vesktop|vesktop|off"
    "Zen Browser|zen_browser|off"
    "Steam & Millennium|steam_millennium|off"
    "Spotify & Spicetify|spotify_spicetify|off"
    "AMD GPU stats in btop|amd_gpu|off"
    "Obsidian|obsidian|off"
    "Blender|blender|off"
    "Claude Desktop|claude_desktop|off"
    "Sober|sober|off"
    "Upscayl|upscayl|off"
    "Wallpapers|wallpapers|off"
    "Profile pictures|pfps|off"
    "My monitor layout (DP-2)|monitors|off"
)

start
note "Vesktop, Steam and Spotify: turn on their theming in Serpantinum settings afterwards."
run_menu
