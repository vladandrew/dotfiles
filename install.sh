#!/bin/bash
# Set up these dotfiles on a Fedora Sway Atomic machine.
#
#   ./install.sh            link configs, create folders, set default apps (fast, offline)
#   ./install.sh --assets   also download what is not packaged in Fedora:
#                           starship and CLI tools, fonts, icon theme, GTK theme, fish plugins
#
# Safe to run again: existing links are left alone, anything else in the way is
# moved to <name>.bak-<timestamp>. Nothing here needs root; the steps that do
# are printed at the end.

set -euo pipefail

DOTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN="$HOME/.local/bin"
STAMP="$(date +%Y%m%d-%H%M%S)"

ASSETS=0
for arg in "$@"; do
    case "$arg" in
        --assets) ASSETS=1 ;;
        -h|--help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

say()  { printf '\033[1m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }

# link <source in repo> <destination>
link() {
    local src=$1 dst=$2
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        info "ok      $dst"
        return
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        mv "$dst" "$dst.bak-$STAMP"
        info "backup  $dst -> $dst.bak-$STAMP"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    info "linked  $dst"
}

# ---------------------------------------------------------------- links
say "Linking configs"
for d in alacritty dunst fish git rofi sway swaylock waybar yazi; do
    link "$DOTS/$d" "$CONFIG/$d"
done
link "$DOTS/starship/starship.toml" "$CONFIG/starship.toml"
# palette overrides for GTK3 (adw-gtk3) and GTK4 (libadwaita) apps
link "$DOTS/gtk/gtk.css" "$CONFIG/gtk-3.0/gtk.css"
link "$DOTS/gtk/gtk.css" "$CONFIG/gtk-4.0/gtk.css"
for f in "$DOTS"/others/applications/*.desktop; do
    link "$f" "$DATA/applications/$(basename "$f")"
done

# ---------------------------------------------------------------- folders
say "Creating folders"
mkdir -p "$HOME/Pictures/screenshots" "$DATA/wallpapers" "$BIN"
if [[ ! -e "$DATA/wallpapers/wallpaper.jpg" ]]; then
    # sway refuses to load the config if the wallpaper is missing
    for fallback in /usr/share/backgrounds/default.jxl /usr/share/backgrounds/default.png; do
        if [[ -e "$fallback" ]]; then
            ln -s "$fallback" "$DATA/wallpapers/wallpaper.jpg"
            info "no wallpaper yet, using $fallback (replace $DATA/wallpapers/wallpaper.jpg)"
            break
        fi
    done
fi

# ---------------------------------------------------------------- default apps
say "Setting default apps"
if command -v xdg-mime >/dev/null; then
    desktop="$DOTS/others/applications/nvim-alacritty.desktop"
    # shellcheck disable=SC2046
    xdg-mime default nvim-alacritty.desktop $(grep '^MimeType=' "$desktop" | cut -d= -f2 | tr ';' ' ')
    command -v update-desktop-database >/dev/null && update-desktop-database "$DATA/applications" 2>/dev/null || true
    info "text and code files open in Neovim (Alacritty)"
else
    info "xdg-mime not found, skipped"
fi

# ---------------------------------------------------------------- assets
fetch() { curl -fsSL --retry 2 -o "$2" "$1"; }

# gh_asset_url <owner/repo> <regex>: URL of the matching asset in the latest release
# (asset names usually carry the version, so they cannot be hard-coded)
gh_asset_url() {
    local json
    json=$(curl -fsSL "https://api.github.com/repos/$1/releases/latest") || return 0
    grep -oE '"browser_download_url": *"[^"]+"' <<<"$json" | cut -d'"' -f4 | grep -E "$2" | head -n1 || true
}

# gh_install <owner/repo> <asset regex> <binary>...: put release binaries in ~/.local/bin
gh_install() {
    local repo=$1 pattern=$2; shift 2
    local b have=1
    for b in "$@"; do [[ -x "$BIN/$b" ]] || have=0; done
    if (( have )); then info "ok      $*"; return; fi
    local url file dir src
    url=$(gh_asset_url "$repo" "$pattern")
    [[ -n "$url" ]] || { info "could not find a release of $repo, skipped"; return; }
    file="$TMP/$(basename "$url")"; dir="$TMP/extract-$(basename "$repo")"
    fetch "$url" "$file"
    mkdir -p "$dir"
    case "$file" in
        *.tar.gz|*.tar.xz) tar -xf "$file" -C "$dir" ;;
        *.zip) unzip -q "$file" -d "$dir" ;;
        *) cp "$file" "$dir/$1" ;;   # the asset is the binary itself
    esac
    for b in "$@"; do
        src=$(find "$dir" -type f -name "$b" | head -n1 || true)
        [[ -n "$src" ]] || { info "no '$b' inside $(basename "$url"), skipped"; continue; }
        install -m755 "$src" "$BIN/$b"
    done
    info "installed $* ($(basename "$url"))"
}

install_cli_tools() {
    gh_install sentriz/cliphist       'linux-amd64$'                                  cliphist
    gh_install ajeetdsouza/zoxide     'zoxide-.*x86_64-unknown-linux-musl\.tar\.gz$'  zoxide
    gh_install BurntSushi/ripgrep     'ripgrep-.*x86_64-unknown-linux-musl\.tar\.gz$' rg
    gh_install eza-community/eza      'eza_x86_64-unknown-linux-musl\.tar\.gz$'       eza
    gh_install sxyazi/yazi            'yazi-x86_64-unknown-linux-musl\.zip$'          yazi ya
    gh_install jesseduffield/lazygit  'lazygit_.*_linux_x86_64\.tar\.gz$'             lazygit
    gh_install dandavison/delta       'delta-.*x86_64-unknown-linux-musl\.tar\.gz$'   delta
}

install_starship() {
    if [[ -x "$BIN/starship" ]]; then info "ok      starship"; return; fi
    local base=https://github.com/starship/starship/releases/latest/download
    local name=starship-x86_64-unknown-linux-musl.tar.gz
    fetch "$base/$name" "$TMP/$name"
    fetch "$base/$name.sha256" "$TMP/$name.sha256"
    echo "$(cat "$TMP/$name.sha256")  $TMP/$name" | sha256sum -c --quiet
    tar -xzf "$TMP/$name" -C "$TMP" starship
    install -m755 "$TMP/starship" "$BIN/starship"
    info "installed starship $("$BIN/starship" --version | awk 'NR==1{print $2}')"
}

# Tools installed as bare binaries do not bring their fish completions along.
COMP="$DATA/fish/vendor_completions.d"

# gh_fish_completions <owner/repo> <asset regex> <command>...: take <command>.fish
# out of a release archive
gh_fish_completions() {
    local repo=$1 pattern=$2; shift 2
    local c have=1
    for c in "$@"; do [[ -s "$COMP/$c.fish" ]] || have=0; done
    if (( have )); then return; fi
    local url file dir src
    url=$(gh_asset_url "$repo" "$pattern")
    [[ -n "$url" ]] || { info "no completions found for $*"; return; }
    file="$TMP/comp-$(basename "$url")"; dir="$TMP/comp-extract-$(basename "$repo")"
    fetch "$url" "$file"
    mkdir -p "$dir"
    case "$file" in
        *.zip) unzip -q "$file" -d "$dir" ;;
        *) tar -xf "$file" -C "$dir" ;;
    esac
    for c in "$@"; do
        src=$(find "$dir" -type f -name "$c.fish" | head -n1 || true)
        if [[ -n "$src" ]]; then install -m644 "$src" "$COMP/$c.fish"; else info "no $c.fish in $(basename "$url")"; fi
    done
}

install_completions() {
    mkdir -p "$COMP"
    gh_fish_completions eza-community/eza  'completions-.*\.tar\.gz$'                     eza
    gh_fish_completions ajeetdsouza/zoxide 'zoxide-.*x86_64-unknown-linux-musl\.tar\.gz$' zoxide
    gh_fish_completions sxyazi/yazi        'yazi-x86_64-unknown-linux-musl\.zip$'         yazi ya
    if [[ -x "$BIN/starship" ]]; then "$BIN/starship" completions fish >"$COMP/starship.fish"; fi
    if command -v netbird >/dev/null; then netbird completion fish >"$COMP/netbird.fish" 2>/dev/null || rm -f "$COMP/netbird.fish"; fi
    info "ok      fish completions in $COMP"
}

install_fonts() {
    local changed=0
    if [[ ! -d "$DATA/fonts/JetBrainsMonoNerdFont" ]]; then
        fetch https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz "$TMP/jbm.tar.xz"
        mkdir -p "$DATA/fonts/JetBrainsMonoNerdFont"
        tar -xJf "$TMP/jbm.tar.xz" -C "$DATA/fonts/JetBrainsMonoNerdFont" --wildcards '*.ttf'
        info "installed JetBrainsMono Nerd Font"; changed=1
    else
        info "ok      JetBrainsMono Nerd Font"
    fi
    if [[ ! -d "$DATA/fonts/Ubuntu" ]]; then
        mkdir -p "$DATA/fonts/Ubuntu"
        for w in Regular Italic Light LightItalic Medium MediumItalic Bold BoldItalic; do
            fetch "https://raw.githubusercontent.com/google/fonts/main/ufl/ubuntu/Ubuntu-$w.ttf" "$DATA/fonts/Ubuntu/Ubuntu-$w.ttf"
        done
        info "installed Ubuntu font"; changed=1
    else
        info "ok      Ubuntu font"
    fi
    if (( changed )); then fc-cache -f "$DATA/fonts" >/dev/null; fi
}

install_icons() {
    if [[ -d "$DATA/icons/Papirus-Dark" ]]; then info "ok      Papirus icons"; return; fi
    fetch https://github.com/PapirusDevelopmentTeam/papirus-icon-theme/archive/refs/heads/master.tar.gz "$TMP/papirus.tar.gz"
    mkdir -p "$TMP/papirus" "$DATA/icons"
    tar -xzf "$TMP/papirus.tar.gz" -C "$TMP/papirus" --strip-components=1 --wildcards '*/Papirus/*' '*/Papirus-Dark/*'
    rm -rf "$DATA/icons/Papirus" "$DATA/icons/Papirus-Dark"
    cp -a "$TMP/papirus/Papirus" "$TMP/papirus/Papirus-Dark" "$DATA/icons/"
    info "installed Papirus and Papirus-Dark icons"
}

install_gtk_theme() {
    if [[ -d "$DATA/themes/adw-gtk3-dark" ]]; then info "ok      adw-gtk3-dark theme"; return; fi
    local url
    url=$(gh_asset_url lassekongo83/adw-gtk3 '\.tar\.xz$')
    [[ -n "$url" ]] || { info "could not find the adw-gtk3 release, skipped"; return; }
    fetch "$url" "$TMP/adw.tar.xz"
    mkdir -p "$TMP/adw" "$DATA/themes"
    tar -xJf "$TMP/adw.tar.xz" -C "$TMP/adw"
    rm -rf "$DATA/themes/adw-gtk3" "$DATA/themes/adw-gtk3-dark"
    cp -a "$TMP/adw/adw-gtk3" "$TMP/adw/adw-gtk3-dark" "$DATA/themes/"
    info "installed adw-gtk3-dark theme"
}

install_fish_plugins() {
    if ! command -v fish >/dev/null; then info "fish not installed yet, skipped plugins"; return; fi
    if fish -c 'functions -q fisher' 2>/dev/null; then
        info "ok      fish plugins (update with: fisher update)"
        return
    fi
    # fish_plugins lists fisher itself, so `fisher update` installs everything
    if timeout 180 fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update' >/dev/null; then
        info "installed fisher and the plugins in fish/fish_plugins"
    else
        info "fish plugin install failed or timed out; run it again later"
    fi
}

if (( ASSETS )); then
    say "Downloading assets"
    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT
    install_starship
    install_cli_tools
    install_completions
    install_fonts
    install_icons
    install_gtk_theme
    install_fish_plugins
fi

# ---------------------------------------------------------------- what is left
say "Left for you"
PACKAGES=(fish alacritty fzf bat fd-find wl-mirror neovim)
missing=()
if command -v rpm >/dev/null; then
    for p in "${PACKAGES[@]}"; do rpm -q "$p" >/dev/null 2>&1 || missing+=("$p"); done
else
    missing=("${PACKAGES[@]}")
fi
if (( ${#missing[@]} )); then
    info "packages:     rpm-ostree install --apply-live ${missing[*]}"
fi
if (( ! ASSETS )); then
    info "assets:       $0 --assets   (starship, CLI tools, fonts, icons, GTK theme, fish plugins)"
fi
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != */fish ]]; then
    info "login shell:  chsh -s /usr/bin/fish"
fi
if ! systemctl --user is-enabled ssh-agent.socket >/dev/null 2>&1; then
    info "ssh agent:    systemctl --user enable --now ssh-agent.socket"
fi
command -v netbird >/dev/null || info "netbird:      see README (own repo, then rpm-ostree install netbird netbird-ui)"
info "then log out and back in (or reload sway with Super+Shift+C)"
