#!/usr/bin/env bash
# My settings in the Omarchy files that can't be symlinked, because Omarchy
# rewrites them: ~/.config/omarchy/shell.json. Also the two things that are
# built and not linked: the hector.menu plugin and the chrome-tabs extension
# (install-chrome-tabs.sh). Safe to re-run. Run by the
# ansible dotfiles role after it has linked the hector.* plugins; prints
# "changed" when it changed something.
set -euo pipefail

shell_json="$HOME/.config/omarchy/shell.json"
before=""

# A fresh install has no user shell.json until something is customized.
if [[ ! -f $shell_json ]]; then
  mkdir -p "$(dirname "$shell_json")"
  cp "${OMARCHY_PATH:-/usr/share/omarchy}/config/omarchy/shell.json" "$shell_json"
else
  before=$(cat "$shell_json")
fi

# The island bar (desktops/omarchy/omarchy/plugins/hector.bar).
if [[ $(jq -r '.bar.id // ""' "$shell_json") != "hector.bar" ]]; then
  omarchy-bar use hector.bar >/dev/null
fi

# My workspaces widget instead of Omarchy's, and no screensaver or lock on
# idle: hypridle (hypr/hypridle.conf) turns the screens off and suspends.
tmp=$(mktemp)
jq '
  (.bar.layout[]?[]? | select(.id == "omarchy.workspaces") | .id) = "hector.workspaces"
  | .idle.screensaver = 0
  | .idle.lock = 0
' "$shell_json" >"$tmp"
if cmp -s "$tmp" "$shell_json"; then rm "$tmp"; else mv "$tmp" "$shell_json"; fi

# The dock is pappa's (bin/pappa shows it, I keep it hidden), so it holds his
# apps: the browser, ChatGPT, Claude and the file manager.
pinned="google-chrome chatgpt com.anthropic.Claude folio"
if [[ $(omarchy dock pinned | xargs) != "$pinned" ]]; then
  # shellcheck disable=SC2086
  omarchy dock pinned $pinned >/dev/null
fi

changed=""

# hector.menu: Omarchy's menu plus my tabs provider. Built here the first
# time; the post-update hook rebuilds it after every Omarchy update.
if [[ ! -d $HOME/.config/omarchy/plugins/hector.menu ]]; then
  "$(dirname "$0")/rebuild-menu.sh" >/dev/null
  changed=1
fi

# The chrome-tabs extension, packed for Chrome's policy to install, and its
# native messaging host manifest.
if [[ $("$(dirname "$0")/install-chrome-tabs.sh") == changed ]]; then
  changed=1
fi

# Fully opaque windows, as before Omarchy (it makes terminals slightly
# see-through, which mutes their colours against the wallpaper).
if [[ $(omarchy-hyprland-window-transparency) != "opaque" ]]; then
  omarchy-hyprland-window-transparency opaque
  changed=1
fi

# Theme overlays (desktops/omarchy/omarchy/themes) only take effect when the
# theme is set, so re-set the current theme if its colours lag behind one.
state="$HOME/.local/state/omarchy/current"
theme=$(cat "$state/theme.name" 2>/dev/null || true)
overlay="$HOME/.config/omarchy/themes/$theme/colors.toml"
if [[ -n $theme && -f $overlay ]] && ! cmp -s "$overlay" "$state/theme/colors.toml"; then
  omarchy-theme-set "$theme" >/dev/null
  changed=1
fi

# The tmux status bar and starship prompt in the current theme's colours (the
# theme-set hooks keep them up to date from here on). Doesn't count as a change.
"$(dirname "$0")/tmux-theme.sh" || true
"$(dirname "$0")/starship-theme.sh" || true

[[ -z $changed && $(cat "$shell_json") == "$before" ]] || echo changed
