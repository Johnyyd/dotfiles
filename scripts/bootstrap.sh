#!/bin/bash
# User-level bootstrap for the macOS-on-Omarchy look.
#
# No sudo: fonts, icons and cursors are installed under ~/.local, which is
# where every XDG lookup already looks first. Run chezmoi apply before this.
set -euo pipefail

say() { printf '==> %s\n' "$*"; }

# ---------------------------------------------------------------- Inter 4.1
if ! fc-list : family | grep -qi '^Inter$'; then
  say "Installing Inter 4.1 to ~/.local/share/fonts/Inter"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fL --retry 3 -o "$tmp/inter.zip" \
    https://github.com/rsms/inter/releases/download/v4.1/Inter-4.1.zip
  unzip -oq "$tmp/inter.zip" -d "$tmp/inter"
  mkdir -p "$HOME/.local/share/fonts/Inter"
  find "$tmp/inter" -type f \( -name '*.ttf' -o -name '*.otf' \) \
    -exec cp -f {} "$HOME/.local/share/fonts/Inter/" \;
  fc-cache -f >/dev/null
else
  say "Inter already installed"
fi

# ------------------------------------------------- WhiteSur icons and cursors
if [ ! -d "$HOME/.local/share/icons/WhiteSur" ]; then
  say "Installing WhiteSur icons to ~/.local/share/icons"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fL --retry 3 -o "$tmp/icons.tar.gz" \
    https://github.com/vinceliuice/WhiteSur-icon-theme/archive/refs/heads/master.tar.gz
  tar xzf "$tmp/icons.tar.gz" -C "$tmp"
  ( cd "$tmp/WhiteSur-icon-theme-master" && bash install.sh -t default )
else
  say "WhiteSur icons already installed"
fi

if [ ! -d "$HOME/.local/share/icons/WhiteSur-cursors" ]; then
  say "Installing WhiteSur cursors to ~/.local/share/icons"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fL --retry 3 -o "$tmp/cursors.tar.gz" \
    https://github.com/vinceliuice/WhiteSur-cursors/archive/refs/heads/master.tar.gz
  tar xzf "$tmp/cursors.tar.gz" -C "$tmp"
  ( cd "$tmp/WhiteSur-cursors-master" && bash install.sh )
else
  say "WhiteSur cursors already installed"
fi

# ------------------------------------------------------- desktop defaults
say "Applying GTK, icon and cursor defaults"
gsettings set org.gnome.desktop.interface font-name 'Inter 11'
gsettings set org.gnome.desktop.interface document-font-name 'Inter 11'
gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10'
gsettings set org.gnome.desktop.interface icon-theme 'WhiteSur'
gsettings set org.gnome.desktop.interface cursor-theme 'WhiteSur-cursors'
hyprctl setcursor WhiteSur-cursors 24 >/dev/null 2>&1 || true

# Terminal fonts stay monospace even though the UI font is Inter.
if [ -f "$HOME/.config/ghostty/config" ]; then
  sed -i 's/^font-family = .*/font-family = "JetBrainsMono Nerd Font"/' "$HOME/.config/ghostty/config"
fi
if [ -f "$HOME/.config/foot/foot.ini" ]; then
  sed -i 's/^font=.*/font=JetBrainsMono Nerd Font:size=9/' "$HOME/.config/foot/foot.ini"
fi

say "Done. Log out and back in once so every app picks up XCURSOR_THEME."
