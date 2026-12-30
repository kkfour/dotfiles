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
curl -fsSL https://install.serpantinum.dev | bash &&
curl -fsSL https://raw.githubusercontent.com/kkfour/dotfiles/main/install.sh | bash
```

The first line installs Serpantinum, the second my dotfiles. When Serpantinum finishes, choose **exit**, not reboot, or the second line won't run. If you did reboot, run just that line. It's also how you update later, and is safe to repeat. Configs that differ are replaced without a backup.

Extra apps (Vesktop, Zen Browser, Steam, Spotify, Obsidian, Blender, Claude Desktop, Sober, Upscayl, TONE3000):

```sh
bash ~/dotfiles/optional/install.sh
```

## Windows

The apps, themes and configs that also work on Windows 10/11. Run in a normal PowerShell window, not as administrator:

```powershell
irm https://raw.githubusercontent.com/kkfour/dotfiles/main/windows/install.ps1 | iex
```

## Commands

- `update`: update the system, Pacman, Paru, Flatpak
- `files`: open the file manager in the current folder
- `pacman`: runs with `sudo` automatically

## Credits

[Serpantinum](https://github.com/ilyamiro/serpantinum) · [system24](https://github.com/refact0r/system24) · [Spicetify](https://github.com/spicetify) · [Millennium](https://github.com/SteamClientHomebrew/Millennium)
