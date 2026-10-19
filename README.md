# hyprland-dotfiles

My Hyprland setup on Arch / CachyOS, on top of the [Caelestia](https://github.com/caelestia-dots/shell)
shell. Caelestia provides the bar, launcher, lock screen and colours; these are the changes I make
to it. The same files work on a desktop and a laptop.

The niri version of my desktop is in [niri-dotfiles](https://github.com/chamalkalakshan/niri-dotfiles).

## What's in it

**Layout** (`config/caelestia/hypr-user.lua`)
- Default dwindle layout, but a lone window keeps a 16:9 shape, so on an ultrawide it doesn't
  stretch across the whole screen.
- A window alone on a workspace floats smaller and centred (terminals 1400×900, other apps
  2200×1240) and goes back to tiling when another window joins (`bin/lone-window-float`).
- Snappy window animations with a slight pop, quick workspace slides.
- Nvidia variables only where the Nvidia driver is loaded.

**Clipboard** (`bin/clipboard-menu`, Super+V)
- Caelestia's fuzzel clipboard list, plus Shift+Delete to remove one entry (the list stays open) and
  a "Clear clipboard history" entry that asks first.

**Caelestia** (`config/caelestia/shell.json`, `hypr-vars.lua`)
- Desktop clock bottom-right with a blurred background, audio visualiser, wallpaper lock screen.
- Idle: lock after 10 minutes, screen off after 15, suspend-then-hibernate after 30.
- Volume keys in 1% steps, Dolphin as file manager, plain suspend on the sleep key.

**Window looks** (`config/hypr/hyprland-gui.lua`, made with HyprMod)
- Blur ignores window opacity, wobbly windows, resize by dragging borders, no Hyprland logo.

**Desktop widgets**
- Glass cards and an interactive buddy: [desk-widgets](https://github.com/chamalkalakshan/desk-widgets),
  installed and started by these settings (blurred behind by a Hyprland layer rule).

Also see [boot-theme-sync](https://github.com/chamalkalakshan/boot-theme-sync) to put the wallpaper on
the boot menu, splash and login screen.

## Requirements

- Hyprland and Caelestia (installed first, e.g. with `caelestia install`)
- `quickshell-git`, `fuzzel`, `cliphist`, `dolphin`, `git`, Python 3

## Install

```sh
git clone https://github.com/chamalkalakshan/hyprland-dotfiles
cd hyprland-dotfiles
./install.sh --dry-run     # see what it would do
./install.sh               # asks for your weather location
```

Every file it replaces is copied to `~/.local/share/hyprland-dotfiles/backup-<time>/` first. Then
log out and back in.

## After installing

- **Monitor:** if Hyprland doesn't pick the refresh rate you want, uncomment the `hl.monitor` block
  in `~/.config/caelestia/hypr-user.lua` and fill in your screen.
- To drop a feature, delete its block in `hypr-user.lua`; each one is commented.
