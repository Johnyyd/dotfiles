# dotfiles — macOS look on Omarchy

User-level configuration for an Omarchy 4.5 desktop styled after macOS 26
Tahoe. The palette and packaged theme files live in the separate
`omarchy-macos-theme` repository; this repo holds the things a theme cannot
own: the bar and dock layout, Hyprland motion, user plugins, terminal and GTK
fonts, and the icon/cursor choices.

## What is managed

| Target | Purpose |
| --- | --- |
| `~/.config/omarchy/shell.json` | Minimal glass menu bar, macOS dock pins |
| `~/.config/omarchy/plugins/tringuyen.dock/` | Dock modified to stay visible, reserve space, and draw a glass shelf |
| `~/.config/omarchy/plugins/tringuyen.apple-menu/` | Apple-logo menu-bar button |
| `~/.config/hypr/looknfeel.lua` | Tuned blur, shadows, macOS Spaces motion, dock blur rule |
| `~/.config/fontconfig/fonts.conf` | `monospace` alias used by the shell resolves to Inter |
| `~/.config/gtk-3.0/settings.ini`, `~/.config/gtk-4.0/settings.ini` | Inter UI font, left-side window controls |
| `~/.config/ghostty/config`, `~/.config/foot/foot.ini` | Terminals pinned to JetBrainsMono |
| `~/.config/uwsm/env` | WhiteSur cursor for the whole Wayland session |
| `~/.config/omarchy/hooks/theme-set.d/10-macos-icons.sh` | Re-applies WhiteSur icons/cursor after every theme switch |
| `~/.config/omarchy/hooks/font-set.d/10-terminal-fonts.sh` | Keeps terminals monospace after `omarchy font set` |

## Install on a fresh machine

### One command (no sudo)

```bash
git clone <this-repo> dotfiles
cd dotfiles
./install.sh
```

`install.sh` works from any checkout path; it does not assume `~/dotfiles`.
It installs `chezmoi` user-level if missing, writes `sourceDir` to this
checkout, applies the files, and runs `scripts/bootstrap.sh`. Nothing in
`/usr/share/omarchy/` is modified.

### Uninstall

```bash
./uninstall.sh --yes
```

Restores every managed target, `~/.config/chezmoi/chezmoi.toml`, and the
`gsettings` values it changed from `~/.local/state/omarchy-macos-dotfiles/`,
then removes only files this install created. Downloaded assets in
`~/.local/share` (Inter, WhiteSur) are left in place.

### Manual chezmoi steps

The `install.sh` above wraps these steps:

```bash
# 1. chezmoi (static binary, no sudo)
mkdir -p ~/.local/bin
curl -fL -o ~/.local/bin/chezmoi \
  https://github.com/twpayne/chezmoi/releases/latest/download/chezmoi-linux-amd64
chmod +x ~/.local/bin/chezmoi

# 2. point chezmoi at this checkout
mkdir -p ~/.config/chezmoi
printf 'sourceDir = "%s/dotfiles"\n' "$HOME" > ~/.config/chezmoi/chezmoi.toml

# 3. apply the files
chezmoi apply

# 4. install the user-level assets and set desktop defaults
~/dotfiles/scripts/bootstrap.sh

# 5. rescan plugins and enable installed bar-widget icons without hardcoded ids
~/dotfiles/scripts/rescan-enable-icons.sh
```

Apply the theme itself first (or after — both are independent):

```bash
omarchy theme install ~/Documents/GitHub/omarchy-macos-theme
omarchy theme set "Omarchy Macos Theme"
```

The theme-set hook restores WhiteSur icons and cursors; the theme's own
`icons.theme` would otherwise put Yaru back on the next theme switch.

## Daily workflow

chezmoi keeps copies, not symlinks. Edit the live file, then record it:

```bash
chezmoi re-add ~/.config/hypr/looknfeel.lua
chezmoi diff
chezmoi apply
```

To edit through chezmoi instead:

```bash
chezmoi edit ~/.config/omarchy/shell.json
chezmoi apply
```

## External assets (not vendored)

Inter, WhiteSur icons and WhiteSur cursors are fetched by
`scripts/bootstrap.sh` into `~/.local/share`. They are large and carry their
own licences, so they are not committed here.

## Notes

- Nothing in `/usr/share/omarchy/` is modified.
- The dock is a clone of `omarchy.dock`. Third-party plugins do not receive
  `shellConfig`, so the clone reads `~/.config/omarchy/shell.json` directly.
- On a 1366×768 / Intel HD 5500 machine the blur is deliberately smaller
  (`size 4`, `passes 2`) than the theme's full setting.
