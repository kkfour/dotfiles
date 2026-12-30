# dotfiles

My Hyprland desktop on Arch / CachyOS, built on [Serpantinum](https://github.com/ilyamiro/serpantinum): kitty, fish, btop, micro, and a fastfetch that greets you with one of five cats.

## Install

Copy, paste, and pick what you want from the menu. Run it as your normal user, not root.

```sh
sudo pacman -Syu --needed git && git clone https://github.com/kkfour/dotfiles ~/dotfiles && bash ~/dotfiles/base/install.sh
```

> When Serpantinum finishes, choose **exit**, not reboot, or the configs won't be copied. If you did reboot, run the script again.

### Extra apps

```sh
bash ~/dotfiles/optional/install.sh
```

## What's inside

| Script | What it can install |
| --- | --- |
| `base/install.sh` | Hyprland, kitty, fish, fastfetch, btop, micro, flatpak, paru, Serpantinum and the configs |
| `optional/install.sh` | Vesktop, Zen Browser, Steam + Millennium, Spotify + Spicetify, AMD GPU stats for btop, my monitor layout |

- Any config that gets replaced is first saved to `~/home-backup-<date>`.
- For themed apps, turn on their theming in Serpantinum's settings afterwards.
- The monitor layout only fits my own screens. Skip it, or edit `~/.config/hypr/config/monitors.lua`.

## Commands

- `update` updates everything: system, AUR and flatpak.
- `files` opens the file manager in the current folder.
- `dotsave` saves config changes back to this repo (for my own use). `dotsave PATH` starts tracking a new config, and `dotsave -o PATH` puts it under `optional/`.

## Credits

[Serpantinum](https://github.com/ilyamiro/serpantinum) · [system24](https://github.com/refact0r/system24) by refact0r · [Spicetify](https://github.com/spicetify) and its text theme · [Millennium](https://github.com/SteamClientHomebrew/Millennium)
