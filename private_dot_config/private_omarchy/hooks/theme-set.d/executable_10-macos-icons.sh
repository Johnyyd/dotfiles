#!/bin/bash
# Keep the user-installed macOS icon and cursor themes after an Omarchy theme
# switch, but only while the macOS theme is the one being set: every other
# theme should keep the icon-theme it ships.
set -u

case "${1:-}" in
  *[Mm]acos*) ;;
  *) exit 0 ;;
esac

if [ -d "$HOME/.local/share/icons/WhiteSur" ]; then
  gsettings set org.gnome.desktop.interface icon-theme "WhiteSur"
fi

if [ -d "$HOME/.local/share/icons/WhiteSur-cursors" ]; then
  gsettings set org.gnome.desktop.interface cursor-theme "WhiteSur-cursors"
  if command -v hyprctl >/dev/null 2>&1; then
    hyprctl setcursor WhiteSur-cursors 24 >/dev/null 2>&1 || true
  fi
fi
