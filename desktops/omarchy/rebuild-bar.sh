#!/usr/bin/env bash
# Rebuilds the hector.bar plugin from Omarchy's current bar plus my island
# changes (hector-bar.patch). Run it when an Omarchy update breaks the bar: the
# shell then logs "bar option hector.bar failed to load" and falls back to
# omarchy.bar. If the patch no longer applies, nothing is changed; update the
# patch against the new Bar.qml and run it again.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
plugin="$here/omarchy/plugins/hector.bar"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

cp -aL "${OMARCHY_PATH:-/usr/share/omarchy}/shell/plugins/bar/." "$stage/"
jq '.id = "hector.bar" | .name = "My Bar" | .omarchy.clonedFrom = "omarchy.bar"' \
  "$stage/manifest.json" >"$stage/manifest.json.tmp"
mv "$stage/manifest.json.tmp" "$stage/manifest.json"
patch --no-backup-if-mismatch -d "$stage" -p1 <"$here/hector-bar.patch"

rm -rf "$plugin"
mv "$stage" "$plugin"
trap - EXIT
echo "Rebuilt $plugin from $(pacman -Q omarchy 2>/dev/null || echo Omarchy)"
