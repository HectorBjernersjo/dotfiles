#!/usr/bin/env bash
# Builds the hector.menu plugin: Omarchy's current menu plus the "tabs"
# provider (hector-menu.patch), which no config file can add. The plugin is a
# build product in ~/.config/omarchy/plugins, not a file in this repo, so it
# follows Omarchy's menu: the post-update hook runs this after every update.
# If the patch no longer applies, the old plugin stays as it was and a
# notification says so; update the patch against the new menu and run this
# again.
set -euo pipefail

here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
plugins="$HOME/.config/omarchy/plugins"
plugin="$plugins/hector.menu"
mkdir -p "$plugins"
stage=$(mktemp -d "$plugins/.hector.menu.XXXXXX")
trap 'rm -rf "$stage"' EXIT

cp -aL "${OMARCHY_PATH:-/usr/share/omarchy}/shell/plugins/menu/." "$stage/"
# clonedFrom makes the shell open this plugin wherever omarchy.menu is asked for.
jq '.id = "hector.menu" | .name = "My Omarchy menu" | .omarchy.clonedFrom = "omarchy.menu"' \
  "$stage/manifest.json" >"$stage/manifest.json.tmp"
mv "$stage/manifest.json.tmp" "$stage/manifest.json"
if ! patch --quiet --no-backup-if-mismatch -d "$stage" -p1 <"$here/hector-menu.patch"; then
  omarchy-notification-send -u critical -g 󰍜 "hector.menu is out of date" \
    "hector-menu.patch no longer applies to Omarchy's menu. See desktops/omarchy/rebuild-menu.sh."
  exit 1
fi

if diff -rq "$stage" "$plugin" >/dev/null 2>&1; then
  echo "$plugin is up to date"
  exit 0
fi

rm -rf "$plugin"
mv "$stage" "$plugin"
trap - EXIT

# The shell finds the plugin a moment after it is asked to look.
omarchy-shell shell rescanPlugins >/dev/null
for _ in {1..40}; do
  omarchy-plugin-list --json | jq -e 'any(.[]; .id == "hector.menu")' >/dev/null && break
  sleep 0.05
done
omarchy-plugin-enable hector.menu >/dev/null
# The menu stays loaded between uses, and a loaded one keeps its old code
# through a plugin reload. Only a new shell runs the new code.
omarchy-restart-shell >/dev/null
echo "Rebuilt $plugin from $(pacman -Q omarchy 2>/dev/null || echo Omarchy)"
