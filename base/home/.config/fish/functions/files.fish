function files --description "Open the file manager in the current folder"
    # ski comes with Serpantinum; other desktops open their own file manager
    set -l app xdg-open
    command -q ski; and set app ski
    $app . &>/dev/null &
    disown
end
