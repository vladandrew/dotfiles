# dotfiles

Target: Fedora Sway Atomic (Sericea) 44. Most of the desktop (sway, waybar, dunst,
rofi, swayidle/swaylock, grim/slurp, wlsunset, nm-applet, tuned-ppd) is in the base image.

## Packages

Layered:

```
rpm-ostree install fish alacritty fzf bat fd-find wl-mirror
```

`wl-mirror` is only needed for the mirror step of `$mod+p` (sway can't clone outputs).

Installed per user, from GitHub, no layering:

| What | Source | Where |
|---|---|---|
| starship | starship/starship release, `x86_64-unknown-linux-musl` | `~/.local/bin/starship` |
| JetBrainsMono Nerd Font | ryanoasis/nerd-fonts release, `JetBrainsMono.tar.xz` | `~/.local/share/fonts/JetBrainsMonoNerdFont` |
| Ubuntu font | google/fonts `ufl/ubuntu/*.ttf` | `~/.local/share/fonts/Ubuntu` |
| Papirus / Papirus-Dark icons | PapirusDevelopmentTeam/papirus-icon-theme release | `~/.local/share/icons` |
| Yaru-Amber-dark GTK theme | Jannomag/Yaru-Colors `Themes/Yaru-Amber{,-dark}` (dark links into base) | `~/.local/share/themes` |

Then `fc-cache -f`.

## Install

```
for d in alacritty dunst fish rofi sway waybar; do ln -s ~/dotfiles/$d ~/.config/$d; done
mkdir -p ~/Pictures/screenshots ~/.local/share/wallpapers   # put wallpaper.jpg there
```

Notes:

- `sway/config` includes Fedora's `/usr/share/sway/config.d`, so volume/brightness/media
  keys, the polkit agent and XDG autostart (nm-applet) come from Fedora.
  `sway/config.d/90-bar.conf` and `90-swayidle.conf` are empty on purpose to disable
  Fedora's bar and swayidle in favour of ours.
- Waybar power profile uses the built-in `power-profiles-daemon` module (tuned-ppd).
- `$mod+p` cycles internal only -> external only -> mirror (`sway/display-mode-switch`).
  New external monitors are extended to the right by sway itself, no kanshi needed.

## Fish

```
# Fisher as a plugin manager for fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
fisher install PatrickF1/fzf.fish
# on a new machine with this repo linked, `fisher update` installs everything in fish/fish_plugins
```

## Extra

```
systemctl --user enable --now ssh-agent.socket
```
