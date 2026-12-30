set -g fish_greeting

if status is-interactive
    fastfetch
end

function pacman
    sudo pacman $argv
end

function files
    ski . &>/dev/null &
    disown
end

function update
    # paru updates the normal packages too
    if type -q paru
        paru -Syu --noconfirm
    else
        sudo pacman -Syu --noconfirm
    end
    if type -q flatpak
        flatpak update -y
    end
end
