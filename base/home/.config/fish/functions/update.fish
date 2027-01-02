function update --description "Update the system, Pacman, Paru and Flatpak, then restore my theme apps"
    sudo pacman -Syu --noconfirm
    paru -Syu --noconfirm
    flatpak update -y
    theme_apps
end
