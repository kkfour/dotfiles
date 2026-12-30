#!/usr/bin/env bash
# Installs these dotfiles and optional apps on Arch. Run as your normal user.
set -u

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERPANTINUM_URL="https://raw.githubusercontent.com/ilyamiro/serpantinum/master/install/install.sh"
BASE_PACKAGES=(micro fish starship btop rocm-smi-lib dconf hyprland xdg-desktop-portal-hyprland qt6-wayland kitty)
MILLENNIUM_THEME_ID="ipYjqODds05KMcvh7QJn"
KEYBINDS_FILE="$HOME/.config/hypr/config/keybinds.lua"
SPICETIFY_THEME="text"
SERPANTINUM_STATE="$HOME/.local/state/serpantinum/version"

# --- Helpers ----------------------------------------------------------------
get()   { paru -S --needed --noconfirm "$@"; }
launch(){ setsid -f "$@" </dev/null >/dev/null 2>&1; }
quit()  { pkill -x "$1"; sleep 2; }
fail()  { gum style --foreground 1 "$*"; return 1; }
# ask <line>...: show instructions and wait for Enter
ask()   { gum style --border normal --border-foreground 5 --padding "0 1" "$@"; read -rp "Press Enter to continue… " _; }

# --- Steps ------------------------------------------------------------------
serpantinum() {
    local script
    script=$(curl -fsSL "$SERPANTINUM_URL") || fail "Could not download the Serpantinum installer" || return
    bash -c "$script"
}

base_packages() { get "${BASE_PACKAGES[@]}"; }

home_folder() {
    [[ -d $DIR/home ]] || fail "Folder not found: $DIR/home" || return
    # back up files that are about to be overwritten
    local backup="$HOME/home-backup-$(date +%F_%H-%M-%S)" f
    while IFS= read -r -d '' f; do
        [[ -e $HOME/$f || -L $HOME/$f ]] || continue
        mkdir -p "$backup"
        (cd "$HOME" && cp -a --parents "$f" "$backup/") || fail "Backup failed for $f" || return
    done < <(cd "$DIR/home" && find . ! -type d -printf '%P\0')
    cp -rT "$DIR/home" "$HOME"
}

# Runs after Serpantinum, which enables SDDM. Takes effect on the next boot.
ly_login() {
    get ly || return
    # switch off the current login manager (SDDM, GDM...), if any; it stays installed
    if [[ -L /etc/systemd/system/display-manager.service ]]; then
        sudo systemctl disable display-manager.service || return
    fi
    # otherwise Serpantinum's updater turns SDDM back on
    [[ ! -f $SERPANTINUM_STATE ]] || sed -i 's/^OPT_SDDM=.*/OPT_SDDM="false"/' "$SERPANTINUM_STATE" || return
    # ly replaces the tty1 login prompt; --force takes over its autovt@tty1 alias
    sudo systemctl disable getty@tty1.service &&
        sudo systemctl enable --force ly@tty1.service
}

vesktop() { get vesktop-bin; }

zen_browser() {
    get zen-browser-bin || return
    [[ ! -f $KEYBINDS_FILE ]] || sed -i 's/\bfirefox\b/zen-browser/g' "$KEYBINDS_FILE"
}

steam_millennium() {
    get steam || return
    launch steam    # first launch creates Steam's files
    ask "Log in to Steam in the window that just opened."
    quit steam; quit steamwebhelper

    get millennium-bin || return
    launch steam
    ask "Install the Millennium theme:" \
        "1. Steam menu > Millennium > Themes > Install a theme" \
        "2. Enter theme ID: $MILLENNIUM_THEME_ID" \
        "3. Enable Material-Theme, open its settings (drop-down on the right)" \
        "4. Set \"Color\" to \"Matugen\""
    quit steam; quit steamwebhelper
}

spotify_spicetify() {
    get spotify spicetify-bin || return
    launch spotify  # first launch creates Spotify's files
    ask "Log in to Spotify in the window that just opened."
    quit spotify

    # Spicetify patches Spotify in place
    sudo chmod a+wr /opt/spotify && sudo chmod -R a+wr /opt/spotify/Apps || return
    local css="$DIR/home/.config/spicetify/Themes/$SPICETIFY_THEME/user.css"
    install -Dm644 "$css" "$HOME/.config/spicetify/Themes/$SPICETIFY_THEME/user.css" || return
    spicetify config current_theme "$SPICETIFY_THEME" color_scheme matugen extensions flatBackgrounds.js &&
        spicetify backup apply -n
}

# menu label -> function, in install order
ORDER=("Serpantinum dots" "Base packages" "Home folder" "Ly login manager" "Vesktop" "Zen Browser" "Steam & Millennium" "Spotify & Spicetify")
declare -A STEPS=(
    ["Serpantinum dots"]=serpantinum
    ["Base packages"]=base_packages
    ["Home folder"]=home_folder
    ["Ly login manager"]=ly_login
    ["Vesktop"]=vesktop
    ["Zen Browser"]=zen_browser
    ["Steam & Millennium"]=steam_millennium
    ["Spotify & Spicetify"]=spotify_spicetify
)

# --- Main -------------------------------------------------------------------
[[ $EUID -eq 0 ]] && { echo "Do not run this script as root."; exit 1; }
sudo -v || exit 1
while sleep 50; do sudo -n true; done 2>/dev/null &
KEEPALIVE=$!
trap 'kill $KEEPALIVE 2>/dev/null' EXIT
for tool in paru gum; do
    command -v "$tool" >/dev/null || sudo pacman -S --needed --noconfirm "$tool" || exit 1
done

clear
gum style --foreground 2 "$(<"$DIR/assets/logo.txt")"
gum style --foreground 8 "Apps: turn on their theming in Serpantinum settings afterwards."
mapfile -t CHOSEN < <(gum choose --no-limit --header "Select what to install (space to toggle)" \
    --selected "Serpantinum dots,Base packages,Home folder,Ly login manager" "${ORDER[@]}")
(( ${#CHOSEN[@]} )) || { echo "Nothing selected."; exit 0; }
printf '  · %s\n' "${CHOSEN[@]}"
gum confirm "Install these?" || exit 0

start=$SECONDS
gum style --bold --foreground 2 "==> Updating system"
sudo pacman -Syu --noconfirm || { fail "System update failed, stopping."; exit 1; }

RESULTS=()
for name in "${CHOSEN[@]}"; do
    gum style --bold --foreground 2 "==> $name"
    if "${STEPS[$name]}"; then RESULTS+=("✓ $name"); else RESULTS+=("✗ $name"); fi
done

echo
printf '%s\n' "${RESULTS[@]}"
echo "Finished in $(( (SECONDS - start) / 60 ))m $(( (SECONDS - start) % 60 ))s."
[[ ${RESULTS[*]} == *✗* ]] && echo "Some steps failed; scroll up for their output."
gum confirm "Reboot now?" && systemctl reboot
