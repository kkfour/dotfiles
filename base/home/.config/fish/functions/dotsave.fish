function dotsave --description "Save tracked configs to GitHub; 'dotsave [-o] PATH' starts tracking a new one"
    argparse -n dotsave o/optional -- $argv; or return
    set -l repo ~/dotfiles
    set -l home (path resolve ~)
    set -l git git -C $repo
    set -l part base
    set -q _flag_optional; and set part optional

    if not test -d $repo/.git
        echo "dotsave: no git repo at $repo" >&2
        return 1
    end

    # saving over newer changes on GitHub would undo them
    if not $git fetch -q
        echo "dotsave: can't reach GitHub" >&2
        return 1
    end
    if test ($git rev-list --count HEAD..@{u}) -gt 0
        echo "GitHub has newer changes. Get them first:" >&2
        echo "  git -C ~/dotfiles pull --rebase --autostash" >&2
        echo "  bash ~/dotfiles/base/install.sh    # tick only Configs" >&2
        return 1
    end

    # start tracking any paths given
    for p in $argv
        set -l full (path resolve -- $p)
        if not test -e "$full"; or not string match -q -- "$home/*" $full
            echo "dotsave: not found in your home folder: $p" >&2
            return 1
        end
        set -l dest $repo/$part/home/(string replace -- "$home/" "" $full)
        if test -d $full
            mkdir -p $dest; and cp -r --no-preserve=mode $full/. $dest/; or return
        else
            mkdir -p (path dirname $dest); and cp --no-preserve=mode $full $dest; or return
        end
    end

    # refresh everything already tracked
    for f in ($git ls-files -z -- base/home optional/home | string split0)
        set -l live $home/(string replace -r '^(base|optional)/home/' '' -- $f)
        if not test -e $live
            echo "Not on this PC, keeping the saved copy: $f"
        else if not cmp -s $live $repo/$f
            mkdir -p (path dirname $repo/$f); and cp --no-preserve=mode $live $repo/$f; or return
        end
    end

    $git add -A; or return
    if not $git diff --cached --quiet
        $git --no-pager diff --cached
        echo
        $git --no-pager diff --cached --stat
        if $git diff --cached | string match -qri '^\+.*(passw(or)?d|secret|api.?key|token|private key)'
            set_color red
            echo "Careful: a new line mentions a password, key or token. Check it before saving."
            set_color normal
        end
        read -l -P "Save these to GitHub? [y/N] " answer
        if not string match -qi y -- $answer
            $git reset -q
            echo "Nothing uploaded."
            return 1
        end
        $git -c user.name=kkfour -c user.email=285066288+kkfour@users.noreply.github.com \
            commit -q -m "Update configs "(date +%F); or return
    else if test ($git rev-list --count @{u}..HEAD) -eq 0
        echo "Already up to date."
        return 0
    end

    if $git push -q
        echo "Saved to GitHub."
    else
        echo "Upload failed, but the changes are committed. Run dotsave again to retry." >&2
        return 1
    end
end
