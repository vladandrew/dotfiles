# dotfiles

Sway desktop for Fedora Sway Atomic (Sericea) 44. Most of the desktop (sway, waybar,
dunst, rofi, swayidle/swaylock, grim/slurp, wlsunset, nm-applet, tuned-ppd) is in the
base image.

## Install

```
git clone git@github.com:vladandrew/dotfiles.git ~/dotfiles
rpm-ostree install --apply-live fish alacritty fzf bat fd-find wl-mirror neovim
~/dotfiles/install.sh --assets
chsh -s /usr/bin/fish
systemctl --user enable --now ssh-agent.socket
```

`install.sh` links each config folder into `~/.config`, creates the screenshot and
wallpaper folders, and makes Neovim the default app for text and code files. It is safe
to run again; anything in the way is moved to `<name>.bak-<timestamp>`.

`--assets` also downloads what Fedora does not package, into the home directory:

| What | Source | Where |
|---|---|---|
| starship | starship/starship release (sha256 checked) | `~/.local/bin/starship` |
| cliphist, zoxide, ripgrep, eza, yazi, lazygit, delta | latest GitHub release of each | `~/.local/bin` |
| JetBrainsMono Nerd Font | ryanoasis/nerd-fonts release | `~/.local/share/fonts` |
| Ubuntu font | google/fonts `ufl/ubuntu` | `~/.local/share/fonts` |
| Papirus / Papirus-Dark icons | PapirusDevelopmentTeam/papirus-icon-theme | `~/.local/share/icons` |
| adw-gtk3-dark GTK theme | lassekongo83/adw-gtk3 release | `~/.local/share/themes` |
| fish completions for eza, zoxide, yazi, starship, netbird | release archives / generated | `~/.local/share/fish/vendor_completions.d` |
| fish plugins | fisher, from `fish/fish_plugins` | `~/.config/fish` (git-ignored) |

NetBird is layered from its own repository (not in Fedora):

```
sudo tee /etc/yum.repos.d/netbird.repo <<'EOF'
[netbird]
name=netbird
baseurl=https://pkgs.netbird.io/yum/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.netbird.io/yum/repodata/repomd.xml.key
repo_gpgcheck=1
EOF
rpm-ostree install --apply-live netbird netbird-ui
sudo systemctl enable --now netbird && netbird up
```

The peer identity lives in `/var/lib/netbird` (root only); copy that folder to keep the
same peer and IP on a new machine, and never run two machines with it at once.

Put your wallpaper at `~/.local/share/wallpapers/wallpaper.jpg` (sway and the lock screen
use it). Not in the repo: `~/.config/mimeapps.list` (written by `install.sh`).

## What is where

| Folder | Notes |
|---|---|
| `sway/` | `config`, colours and fonts in `settings`, helper scripts next to them |
| `sway/config.d/` | empty files that switch off Fedora's bar, swayidle and grimshot keys |
| `waybar/`, `rofi/`, `dunst/`, `alacritty/`, `swaylock/`, `starship/`, `gtk/` | share one palette: bg `#101010`, bg-alt `#252525`, fg `#f6f1ea`, accent `#afa193` |
| `fish/` | `config.fish`: editor, fzf keys, abbreviations, eza/zoxide/yazi wiring |
| `yazi/` | Enter goes into folders and opens files (`smart-enter` plugin) |
| `git/` | delta as the diff pager (identity stays in `~/.gitconfig`) |
| `others/applications/` | launcher that opens Neovim inside Alacritty |

## Keys

| Keys | Action |
|---|---|
| Super+Return / Super+D | terminal / launcher (apps, commands, then files under `~`) |
| Super+Shift+D | yazi file manager in a new terminal |
| Super+` | dropdown terminal, show / hide (`sway/dropdown`) |
| Super+Q | close window |
| Ctrl+Alt+L | lock screen |
| Super+Alt+Q | power menu |
| Super+P | displays: internal only -> external only -> mirror |
| Print | screenshot menu |
| Super+Shift+/ | cheatsheet window (`cheat` in fish prints the same text, `fish/cheatsheet.md`) |
| Super+Shift+V | clipboard history (`cliphist wipe` clears it) |
| Alt+V (Alacritty) | Vi mode for scrollback |
| Alt+F (fish) | find files; Alt+O in the picker opens with the default app |
| Alt+R or Ctrl+R (fish) | search command history |

## Terminal tools

| Command | What it does |
|---|---|
| `z name` / `zi` | jump to a visited folder by part of its name / pick from a list (zoxide) |
| `ls`, `ll`, `lt` | eza: icons and folders first / long list with git status / tree |
| (automatic) | the folder is listed after every directory change |
| `y` | yazi file manager; quitting leaves the shell in the folder you were in |
| `rg text` | search inside files (ripgrep) |
| `lg` | lazygit |
| `git diff`, `git log -p` | shown through delta (side numbers, syntax colours) |

## Behaviour

- `sway/config` includes Fedora's `/usr/share/sway/config.d`, so volume, brightness and
  media keys, the polkit agent and XDG autostart (nm-applet) come from Fedora. The volume
  popup is hidden by a rule in `dunst/dunstrc`.
- Idle (`sway/idle`): screen off after 410s, lock after 420s, suspend after 900s on
  battery only. Fullscreen windows inhibit idle.
- Low battery (`sway/battery-alert`): notification at 20%, sticky critical one at 10%;
  `sway/battery-alert --test` previews both.
- Waybar power profile uses the built-in `power-profiles-daemon` module (tuned-ppd).
- Display: `eDP-1` at scale 1.6 with adaptive sync. New external monitors are extended
  to the right by sway itself; mirror mode uses `wl-mirror`.
- Bluetooth is powered off at login (`bluetoothctl power on` to use it).
- Dark mode is signalled to apps via `color-scheme prefer-dark`.
