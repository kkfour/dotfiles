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
curl -fsSL https://raw.githubusercontent.com/kkfour/dotfiles/main/install.sh | bash
```

When Serpantinum finishes, choose **exit**, not reboot, or the setup stops there. If you did reboot, run the command again: it's safe to repeat, and skips Serpantinum once it's installed. Replaced configs are saved to `~/home-backup-<date>`.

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
