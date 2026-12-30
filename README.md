# dotfiles

```text
      ^
  c •  •)
   /   |
~(ˍ,J J
```

My Hyprland desktop on Arch / CachyOS, built on [Serpantinum](https://github.com/ilyamiro/serpantinum).

## Install

```sh
bash -c '
sudo pacman -Syu --needed git &&
if [ -d ~/dotfiles ]; then git -C ~/dotfiles pull --ff-only
else git clone https://github.com/kkfour/dotfiles ~/dotfiles; fi &&
if [ ! -f ~/.local/state/serpantinum/version ]; then
    curl -fsSL https://install.serpantinum.dev | bash; fi &&
bash ~/dotfiles/base/install.sh
'
```

When Serpantinum finishes, choose **exit**, not reboot, or the last line won't run. If you did reboot, run the command again: it's safe to repeat, and skips Serpantinum once it's installed. Replaced configs are saved to `~/home-backup-<date>`.

Extra apps (Vesktop, Zen Browser, Steam, Spotify, Obsidian, Blender, Claude Desktop, Sober, Upscayl, TONE3000):

```sh
bash ~/dotfiles/optional/install.sh
```

## Commands

- `update`: update the system, Pacman, Paru, Flatpak
- `files`: open the file manager in the current folder
- `pacman`: runs with `sudo` automatically

## Credits

[Serpantinum](https://github.com/ilyamiro/serpantinum) · [system24](https://github.com/refact0r/system24) · [Spicetify](https://github.com/spicetify) · [Millennium](https://github.com/SteamClientHomebrew/Millennium)
