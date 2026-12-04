#!/bin/bash
# `omarchy font set` rewrites every terminal's font. The macOS theme uses
# Inter for the UI but keeps terminals on a real monospace face.
set -u
mono="JetBrainsMono Nerd Font"

if [ -f "$HOME/.config/ghostty/config" ]; then
  sed -i "s/^font-family = .*/font-family = \"$mono\"/" "$HOME/.config/ghostty/config"
fi
if [ -f "$HOME/.config/foot/foot.ini" ]; then
  sed -i "s/^font=.*/font=$mono:size=9/" "$HOME/.config/foot/foot.ini"
fi
