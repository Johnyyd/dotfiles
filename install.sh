#!/usr/bin/env bash
# Install this chezmoi dotfiles repo, user-level only. No sudo.
#
# Works from any checkout path. Backs up every managed target, plus the
# chezmoi config and the gsettings we change, into ~/.local/state.
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"
XDG_CONFIG_HOME_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_STATE_HOME_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_DIR="$XDG_STATE_HOME_DIR/omarchy-macos-dotfiles"
BACKUP_ROOT="$STATE_DIR/backups"
LATEST_BACKUP="$STATE_DIR/latest-backup"
CHEZMOI_CONFIG_DIR="$XDG_CONFIG_HOME_DIR/chezmoi"
CHEZMOI_CONFIG="$CHEZMOI_CONFIG_DIR/chezmoi.toml"
CHEZMOI_BIN_DIR="$HOME/.local/bin"
CHEZMOI="${CHEZMOI:-}"

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# ------------------------------------------------------------- chezmoi binary
if [ -z "$CHEZMOI" ]; then
  CHEZMOI="$(command -v chezmoi || true)"
fi
if [ -z "$CHEZMOI" ] && [ -x "$CHEZMOI_BIN_DIR/chezmoi" ]; then
  CHEZMOI="$CHEZMOI_BIN_DIR/chezmoi"
fi
if [ -z "$CHEZMOI" ]; then
  command -v curl >/dev/null || die "curl is required to install chezmoi"
  case "$(uname -m)" in
    x86_64|amd64) chezmoi_arch=amd64 ;;
    aarch64|arm64) chezmoi_arch=arm64 ;;
    *) die "unsupported architecture for user-level chezmoi: $(uname -m)" ;;
  esac
  mkdir -p "$CHEZMOI_BIN_DIR"
  say "Installing chezmoi to $CHEZMOI_BIN_DIR/chezmoi (no sudo)"
  curl -fL --retry 3 -o "$CHEZMOI_BIN_DIR/chezmoi" \
    "https://github.com/twpayne/chezmoi/releases/latest/download/chezmoi-linux-$chezmoi_arch"
  chmod +x "$CHEZMOI_BIN_DIR/chezmoi"
  CHEZMOI="$CHEZMOI_BIN_DIR/chezmoi"
fi

# ------------------------------------------------------------------ backups
if [ -e "$LATEST_BACKUP" ]; then
  die "already installed (backup: $(cat "$LATEST_BACKUP")); run ./uninstall.sh first"
fi

backup_dir="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup_dir/files" "$backup_dir/chezmoi"
: > "$backup_dir/targets.tsv"
: > "$backup_dir/gsettings.tsv"

say "Backing up managed targets to $backup_dir"
# List managed files with an empty config: an existing chezmoi.toml must not
# stop us from backing up before we replace it. Fail loudly if listing fails.
managed_list="$backup_dir/managed.list"
empty_config="$backup_dir/chezmoi/empty.toml"
: > "$empty_config"
if ! "$CHEZMOI" --config "$empty_config" --source "$REPO_DIR" --destination "$HOME_DIR" \
  managed --include=files -0 --path-style=absolute > "$managed_list"; then
  die "could not list managed targets; nothing was changed"
fi
mapfile -d '' targets < "$managed_list"

i=0
for target in "${targets[@]}"; do
  [ -n "$target" ] || continue
  name="file-$i"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$backup_dir/files"
    cp -a -- "$target" "$backup_dir/files/$name"
    printf '%s\t%s\t1\n' "$target" "$name" >> "$backup_dir/targets.tsv"
  else
    printf '%s\t%s\t0\n' "$target" "$name" >> "$backup_dir/targets.tsv"
  fi
  i=$((i + 1))
done

# Backup chezmoi.toml, and remember whether we created it.
if [ -e "$CHEZMOI_CONFIG" ] || [ -L "$CHEZMOI_CONFIG" ]; then
  cp -a -- "$CHEZMOI_CONFIG" "$backup_dir/chezmoi/chezmoi.toml"
  printf 'pre-existing\n' > "$backup_dir/chezmoi/chezmoi.toml.state"
else
  printf 'created\n' > "$backup_dir/chezmoi/chezmoi.toml.state"
fi

# Backup the desktop settings scripts/bootstrap.sh will change.
if command -v gsettings >/dev/null 2>&1; then
  for key in font-name document-font-name monospace-font-name icon-theme cursor-theme; do
    value="$(gsettings get org.gnome.desktop.interface "$key" 2>/dev/null || true)"
    printf '%s\t%s\n' "$key" "$value" >> "$backup_dir/gsettings.tsv"
  done
fi

# ------------------------------------------------------ point chezmoi here
mkdir -p "$CHEZMOI_CONFIG_DIR"
repo_dir_toml=${REPO_DIR//\\/\\\\}
repo_dir_toml=${repo_dir_toml//\"/\\\"}
printf 'sourceDir = "%s"\n' "$repo_dir_toml" > "$CHEZMOI_CONFIG"

# ------------------------------------------------------------------- apply
say "Applying chezmoi dotfiles from $REPO_DIR"
"$CHEZMOI" --source "$REPO_DIR" --destination "$HOME_DIR" apply --force

say "Running user-level asset bootstrap"
bash "$REPO_DIR/scripts/bootstrap.sh"

# -------------------------------------------------------------- persist
say "Rescanning shell plugins and enabling installed bar-widget icons"
if command -v omarchy-shell >/dev/null 2>&1; then
  bash "$REPO_DIR/scripts/rescan-enable-icons.sh"
fi

printf '%s\n' "$backup_dir" > "$LATEST_BACKUP"

if command -v hyprctl >/dev/null 2>&1; then hyprctl reload >/dev/null 2>&1 || true; fi

say "Installed. Uninstall with: $REPO_DIR/uninstall.sh --yes"
say "Backup kept at: $backup_dir"
