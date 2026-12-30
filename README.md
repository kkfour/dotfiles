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
sudo pacman -Syu --needed git &&
git clone https://github.com/kkfour/dotfiles ~/dotfiles &&
bash ~/dotfiles/base/install.sh
```

When Serpantinum finishes, choose **exit**, not reboot, or the configs won't be copied. Replaced configs are saved to `~/home-backup-<date>`.

Extra apps (Vesktop, Zen Browser, Steam, Spotify):

```sh
bash ~/dotfiles/optional/install.sh
```

## Credits

[Serpantinum](https://github.com/ilyamiro/serpantinum) · [system24](https://github.com/refact0r/system24) · [Spicetify](https://github.com/spicetify) · [Millennium](https://github.com/SteamClientHomebrew/Millennium)
