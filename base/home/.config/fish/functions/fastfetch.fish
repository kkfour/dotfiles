function fastfetch --description "fastfetch with its pictures tinted to match the theme"
    set -l pictures ~/.config/fastfetch/logo/*
    set -l cache ~/.cache/fastfetch-logo
    # the accent colour Serpantinum picked from the wallpaper
    set -l color (cat ~/.config/kitty/themes/serpantinum.conf 2>/dev/null | string match -rg '^cursor\s+(#\w+)')
    test -n "$color"; or set color white

    # only redo them when the colour or the pictures change
    set -l now "$color $pictures "(path mtime -- $pictures | string join ' ')
    if test "$now" != "$(cat $cache/.made-from 2>/dev/null)"
        set -l new (mktemp -d)
        if magick mogrify -path $new -channel RGB +level-colors "black,$color" \
                -channel A -evaluate multiply 1.3 +channel $pictures
            echo $now >$new/.made-from
            rm -rf $cache; and mv $new $cache
        else
            rm -rf $new
        end
    end
    command fastfetch $argv
end
