function dotsave --description "Save tracked configs to GitHub; 'dotsave PATH' starts tracking a new one"
    set -l repo ~/dotfiles
    set -l home (path resolve ~)
    if not test -d $repo/.git
        echo "dotsave: no git repo at $repo" >&2
        return 1
    end

    # start tracking any paths given
    for p in $argv
        set -l full (path resolve -- $p)
        if not test -e $full; or not string match -q -- "$home/*" $full
            echo "dotsave: not found in your home folder: $p" >&2
            return 1
        end
        set -l dest $repo/home/(string replace -- "$home/" "" $full)
        mkdir -p (path dirname $dest)
        if test -d $full
            mkdir -p $dest
            cp -r --no-preserve=mode $full/. $dest/; or return
        else
            cp --no-preserve=mode $full $dest; or return
        end
    end

    # refresh everything already tracked
    for f in (git -C $repo ls-files -z -- home | string split0)
        set -l live $home/(string replace -r '^home/' '' -- $f)
        if not test -e $live
            echo "Missing on this PC, keeping the saved copy: $f"
        else if not cmp -s $live $repo/$f
            mkdir -p (path dirname $repo/$f)
            cp --no-preserve=mode $live $repo/$f; or return
        end
    end

    git -C $repo add -A; or return
    if not git -C $repo diff --cached --quiet
        git -C $repo --no-pager diff --cached
        echo
        git -C $repo --no-pager diff --cached --stat
        read -l -P "Save these to GitHub? [y/N] " answer
        if not string match -qi y -- $answer
            git -C $repo reset -q
            echo "Nothing uploaded."
            return 1
        end
        git -C $repo -c user.name=kkfour -c user.email=285066288+kkfour@users.noreply.github.com \
            commit -q -m "Update configs "(date +%F); or return
    else if test (git -C $repo rev-list --count @{u}..HEAD) -eq 0
        echo "Already up to date."
        return 0
    end

    if git -C $repo push -q
        echo "Saved to GitHub."
    else
        echo "Upload failed, but the changes are committed. Run dotsave again to retry." >&2
        return 1
    end
end
