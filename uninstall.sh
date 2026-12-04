#!/usr/bin/env bash
# Remove dotfiles installed by ./install.sh and restore the backup it saved.
# User-level only. No sudo. Downloaded fonts/icons in ~/.local are left alone.
set -Eeuo pipefail

HOME_DIR="$HOME"
XDG_CONFIG_HOME_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_STATE_HOME_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_DIR="$XDG_STATE_HOME_DIR/omarchy-macos-dotfiles"
LATEST_BACKUP="$STATE_DIR/latest-backup"
CHEZMOI_CONFIG_DIR="$XDG_CONFIG_HOME_DIR/chezmoi"
CHEZMOI_CONFIG="$CHEZMOI_CONFIG_DIR/chezmoi.toml"

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

backup_dir=""
yes=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --yes|-y) yes=1 ;;
    --backup-dir) shift; backup_dir="${1:-}" ;;
    *) die "unknown argument: $1" ;;
  esac
  shift
done

if [ "$yes" != 1 ]; then
  printf 'Restore backup before ./install.sh and remove these dotfiles? [y/N] '
  read -r answer
  [ "$answer" = y ] || [ "$answer" = Y ] || { echo "Cancelled."; exit 0; }
fi

if [ -z "$backup_dir" ]; then
  [ -f "$LATEST_BACKUP" ] || die "no install backup found: $LATEST_BACKUP"
  backup_dir="$(cat "$LATEST_BACKUP")"
fi
[ -d "$backup_dir" ] || die "backup missing: $backup_dir"
[ -f "$backup_dir/targets.tsv" ] || die "backup manifest missing: $backup_dir/targets.tsv"

say "Restoring managed targets from $backup_dir"
while IFS=$'\t' read -r target name existed; do
  [ -n "${target:-}" ] || continue
  rm -rf -- "$target"
  if [ "${existed:-0}" = 1 ]; then
    mkdir -p -- "$(dirname -- "$target")"
    cp -a -- "$backup_dir/files/$name" "$target"
  else
    # Only prune directories this install created; never ~/.config itself.
    parent="$(dirname -- "$target")"
    if [ "$parent" != "$XDG_CONFIG_HOME_DIR" ]; then
      rmdir "$parent" 2>/dev/null || true
      grandparent="$(dirname -- "$parent")"
      if [ "$grandparent" != "$XDG_CONFIG_HOME_DIR" ] && [ "$grandparent" != "$HOME_DIR" ]; then
        rmdir "$grandparent" 2>/dev/null || true
      fi
    fi
  fi
done < "$backup_dir/targets.tsv"

# ------------------------------------------------------ restore chezmoi
if [ -f "$backup_dir/chezmoi/chezmoi.toml.state" ]; then
  state="$(cat "$backup_dir/chezmoi/chezmoi.toml.state")"
  if [ "$state" = pre-existing ] && [ -e "$backup_dir/chezmoi/chezmoi.toml" ]; then
    mkdir -p "$CHEZMOI_CONFIG_DIR"
    cp -a -- "$backup_dir/chezmoi/chezmoi.toml" "$CHEZMOI_CONFIG"
  else
    rm -f -- "$CHEZMOI_CONFIG"
    rmdir "$CHEZMOI_CONFIG_DIR" 2>/dev/null || true
  fi
fi

# ------------------------------------------------------ restore desktop
if [ -f "$backup_dir/gsettings.tsv" ] && command -v gsettings >/dev/null 2>&1; then
  old_cursor=""
  while IFS=$'\t' read -r key value; do
    [ -n "${key:-}" ] || continue
    [ -n "${value:-}" ] || continue
    gsettings set org.gnome.desktop.interface "$key" "$value" 2>/dev/null || true
    if [ "$key" = cursor-theme ]; then
      old_cursor=$(printf '%s' "$value" | tr -d "'\"")
    fi
  done < "$backup_dir/gsettings.tsv"
  if command -v hyprctl >/dev/null 2>&1 && [ -n "$old_cursor" ]; then
    hyprctl setcursor "$old_cursor" 24 >/dev/null 2>&1 || true
  fi
fi

if command -v fc-cache >/dev/null 2>&1; then fc-cache -f >/dev/null 2>&1 || true; fi
if command -v hyprctl >/dev/null 2>&1; then hyprctl reload >/dev/null 2>&1 || true; fi

# Only undo widgets owned by this dotfiles repo. Restored shell.json already
# restores layout; disabling must not touch other installed plugins or ~/dotfiles.
if command -v omarchy >/dev/null 2>&1; then
  omarchy plugin disable tringuyen.apple-menu >/dev/null 2>&1 || true
  omarchy plugin disable tringuyen.dock >/dev/null 2>&1 || true
fi
if command -v omarchy-shell >/dev/null 2>&1; then
  omarchy-shell shell setPluginEnabled tringuyen.apple-menu false >/dev/null 2>&1 || true
  omarchy-shell shell setPluginEnabled tringuyen.dock false >/dev/null 2>&1 || true
  omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
fi

if command -v omarchy-restart-shell >/dev/null 2>&1; then omarchy-restart-shell >/dev/null 2>&1 || true; fi

rm -rf -- "$backup_dir"
rm -f -- "$LATEST_BACKUP"
rmdir "$STATE_DIR/backups" 2>/dev/null || true
rmdir "$STATE_DIR" 2>/dev/null || true

say "Uninstalled. Backup was restored and removed: $backup_dir"
