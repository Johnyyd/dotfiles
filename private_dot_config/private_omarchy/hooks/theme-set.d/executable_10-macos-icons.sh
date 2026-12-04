#!/bin/bash
# Keep the user-installed macOS icon and cursor themes after an Omarchy theme
# switch: each theme ships its own icon-theme and the session would otherwise
# fall back to Yaru on the next theme set.
set -u

if [ -d "$HOME/.local/share/icons/WhiteSur" ]; then
  gsettings set org.gnome.desktop.interface icon-theme "WhiteSur"
fi

if [ -d "$HOME/.local/share/icons/WhiteSur-cursors" ]; then
  gsettings set org.gnome.desktop.interface cursor-theme "WhiteSur-cursors"
  if command -v hyprctl >/dev/null 2>&1; then
    hyprctl setcursor WhiteSur-cursors 24 >/dev/null 2>&1 || true
  fi
fi
