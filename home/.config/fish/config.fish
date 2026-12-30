set -g fish_greeting
fastfetch

function pacman
    sudo pacman $argv
end

function files
    ski . &>/dev/null &
    disown
end

function update
    sudo pacman -Syu --noconfirm
    paru -Syu --noconfirm
    flatpak update -y
end
