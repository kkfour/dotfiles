# dotfiles

My Hyprland desktop on Arch / CachyOS, built on [Serpantinum](https://github.com/ilyamiro/serpantinum).

![Desktop](assets/screenshots/desktop.png)
![Terminal windows](assets/screenshots/windows.png)

## Install

**1. Install Serpantinum**

```sh
curl -fsSL https://install.serpantinum.dev | bash
```

**2. Install my dotfiles**

```sh
curl -fsSL https://raw.githubusercontent.com/kkfour/dotfiles/main/install.sh | bash
```

Run the second step again whenever you want to update. Configs that differ are replaced without a backup.

My Serpantinum themes are [on its website](https://serpantinum.dev/presets?sort=popular&author=kkfour).

The login screen becomes [ly](https://codeberg.org/fairyglade/ly) after a reboot. Untick it in the menu to keep your current one.

### Without Hyprland

For KDE Plasma or any other desktop on Arch / CachyOS. Installs only my terminal, fish, fastfetch, btop and micro setup, without any themes. Your desktop and login screen stay as they are:

```sh
curl -fsSL https://raw.githubusercontent.com/kkfour/dotfiles/main/install.sh | bash -s universal
```

### Extra apps

Vesktop, Zen Browser, Steam, Spotify, Obsidian, Blender, Claude Desktop, Upscayl and my wallpapers. Works after either install, but the apps are only themed with Serpantinum:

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
- `theme_apps`: put my Spotify, Discord and Steam themes back after a Serpantinum update (`update` does this too)
- `files`: open the file manager in the current folder
- `pacman`: runs with `sudo` automatically

## Credits

[Serpantinum](https://github.com/ilyamiro/serpantinum) · [system24](https://github.com/refact0r/system24) · [Spicetify](https://github.com/spicetify) · [Millennium](https://github.com/SteamClientHomebrew/Millennium)
