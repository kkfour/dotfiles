function theme_apps --description "Put my theme apps back into Serpantinum after it updates"
    set -l serpantinum ~/.local/share/serpantinum/current/src
    set -l apps $serpantinum/assets/matugen/apps
    test -d $apps; or return 0
    for app in ~/dotfiles/assets/serpantinum-apps/*/
        set -l id (path basename $app)
        diff -rq $app $apps/$id &>/dev/null; and continue
        mkdir -p $apps/$id; and cp -r $app/. $apps/$id/; or return
        python3 $serpantinum/scripts/theming/apptheme.py apply --only $id >/dev/null
        echo "Restored the $id theme"
    end
end
