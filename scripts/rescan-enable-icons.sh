#!/usr/bin/env bash
# Rescan Omarchy shell plugins and enable installed bar-widget plugins.
#
# No hardcoded plugin ids. By default only scans user plugins in
# ~/.config/omarchy/plugins; set SCAN_FIRST_PARTY=1 to include built-ins.
# Note: Omarchy has no manifest field saying "has icon"; bar-widget kind does
# not guarantee an icon. Uses `omarchy bar put`, so already placed widgets are
# not moved. Set SECTION=... to force placement, e.g. SECTION=right.
set -Eeuo pipefail

command -v omarchy >/dev/null || { echo "omarchy is required" >&2; exit 1; }
command -v omarchy-shell >/dev/null || { echo "omarchy-shell is required" >&2; exit 1; }
command -v omarchy-plugin-catalog >/dev/null || { echo "omarchy-plugin-catalog is required" >&2; exit 1; }
command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

# Reload plugins first so newly cloned/installed plugins are discovered.
if command -v omarchy-shell >/dev/null; then
  omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
fi

first_party="false"
if [ "${SCAN_FIRST_PARTY:-0}" = "1" ]; then first_party="true"; fi
section="${SECTION:-}"

omarchy-plugin-catalog |
  jq -r \
    --argjson scanFirstParty "$first_party" '
      .[]
      | select((.kinds | index("bar-widget")) != null)
      | select(.barWidgetPath != null)
      | select(($scanFirstParty == true) or ((.firstParty | not)))
      | .id
    ' |
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    # omarchy bar put enables without moving an already placed widget;
    # use omarchy plugin enable + --section only when SECTION is explicit.
    if [ -n "$section" ]; then
      omarchy plugin enable "$id" --section "$section" ||
        printf 'warn: could not enable %s\n' "$id" >&2
    else
      omarchy bar put "$id" ||
        printf 'warn: could not enable %s\n' "$id" >&2
    fi
  done

if command -v fc-cache >/dev/null 2>&1; then fc-cache -f >/dev/null 2>&1 || true; fi

# Reload everything and show shell.json is still valid.
if command -v omarchy >/dev/null; then omarchy restart shell >/dev/null 2>&1 || true; fi
if command -v hyprctl >/dev/null 2>&1; then
  hyprctl reload >/dev/null 2>&1 || true
  hyprctl configerrors
fi
