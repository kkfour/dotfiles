function files --description "Open the file manager in the current folder"
    ski . &>/dev/null &
    disown
end
