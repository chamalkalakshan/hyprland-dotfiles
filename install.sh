#!/usr/bin/env bash
# Puts these Hyprland + Caelestia settings in place (on top of a Caelestia install).
#   ./install.sh               asks for your weather location
#   ./install.sh --dry-run     only show what would be done
#   --lat 6.93 --lon 79.85     location without asking
#   --no-widgets               don't install the desktop widgets
# Replaced files are copied to ~/.local/share/hyprland-dotfiles/backup-<time>/ first.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
DRY=0; WIDGETS=1; LAT=""; LON=""
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) DRY=1 ;; --no-widgets) WIDGETS=0 ;;
        --lat) LAT=$2; shift ;; --lon) LON=$2; shift ;;
        -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 1 ;;
    esac; shift
done
[ "$(id -u)" = 0 ] && { echo "Run as your normal user." >&2; exit 1; }
BACKUP="$HOME/.local/share/hyprland-dotfiles/backup-$(date +%Y%m%d-%H%M%S)"
say() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
run() { if [ "$DRY" = 1 ]; then note "[dry-run] $*"; else "$@"; fi; }

say "Checking packages"
missing=()
for p in hyprland fuzzel cliphist dolphin git; do pacman -Qq "$p" &>/dev/null || missing+=("$p"); done
pacman -Qq quickshell-git &>/dev/null || pacman -Qq quickshell &>/dev/null || missing+=(quickshell-git)
[ ${#missing[@]} -eq 0 ] && note "all there" || note "missing: ${missing[*]}"
command -v caelestia >/dev/null || note "Caelestia not found: install it first (https://github.com/caelestia-dots/shell), then run this again."

if [ -z "$LAT" ] || [ -z "$LON" ]; then
    if [ "$DRY" = 1 ]; then LAT=${LAT:-0}; LON=${LON:-0}
    else read -rp "    Weather latitude:  " LAT; read -rp "    Weather longitude: " LON; LAT=${LAT:-0}; LON=${LON:-0}; fi
fi

put() {   # put SRC DST [MODE]
    local src="$HERE/$1" dst="$2" mode="${3:-644}" tmp; tmp=$(mktemp)
    sed -e "s|{{LAT}}|$LAT|g" -e "s|{{LON}}|$LON|g" "$src" > "$tmp"
    if [ -e "$dst" ] && cmp -s "$tmp" "$dst"; then rm -f "$tmp"; return; fi
    if [ -e "$dst" ]; then run mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"; run cp -a "$dst" "$BACKUP/${dst#$HOME/}"; fi
    note "$dst"
    [ "$DRY" = 1 ] && { rm -f "$tmp"; return; }
    mkdir -p "$(dirname "$dst")"; install -m "$mode" "$tmp" "$dst"; rm -f "$tmp"
}
say "Caelestia + Hyprland settings"
put config/caelestia/hypr-user.lua "$HOME/.config/caelestia/hypr-user.lua"
put config/caelestia/hypr-vars.lua "$HOME/.config/caelestia/hypr-vars.lua"
put config/caelestia/shell.json "$HOME/.config/caelestia/shell.json"
put config/hypr/hyprland-gui.lua "$HOME/.config/hypr/hyprland-gui.lua"
say "Scripts (~/.local/bin)"
put bin/lone-window-float "$HOME/.local/bin/lone-window-float" 755
put bin/clipboard-menu "$HOME/.local/bin/clipboard-menu" 755

if [ "$WIDGETS" = 1 ]; then
    say "Desktop widgets + buddy"
    W="$HOME/.config/quickshell/desk-widgets"
    if [ -e "$W" ]; then note "$W already there: left alone"
    else
        run git clone -q https://github.com/chamalkalakshan/desk-widgets "$W"
        run "$W/helpers/build.sh" || note "lock helper not built (needs gcc, wayland-scanner): see its README"
    fi
fi
[ "$DRY" = 0 ] && command -v hyprctl >/dev/null && hyprctl reload >/dev/null 2>&1 || true
say "Done. Log out and back in to start the widgets and the lone-window helper."
[ -d "$BACKUP" ] && note "Replaced files were saved in $BACKUP"
exit 0
