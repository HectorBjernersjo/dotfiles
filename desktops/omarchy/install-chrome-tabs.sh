#!/usr/bin/env bash
# Gets the chrome-tabs extension into Chrome without a click. Chrome only
# installs an extension by itself when a policy forces it to, from a packed
# .crx, so this packs chrome-tabs/ and writes, under ~/.local/share/chrome-tabs:
#
#   key.pem          this machine's signing key; the extension's id comes from it
#   chrome-tabs.crx  the packed extension
#   updates.xml      tells Chrome which version the .crx is
#   policy.json      the policy; the ansible dotfiles role copies it to
#                    /etc/opt/chrome/policies/managed/, the one step needing root
#
# and the native messaging host manifest that lets the extension start
# bin/chrome-tabs. Chrome picks up a new version by itself within a few hours,
# or at once from chrome://extensions, Update. Safe to re-run; prints "changed"
# when it changed something. Run by setup.sh.
set -euo pipefail

here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd -P)
source="$here/chrome-tabs"
state="$HOME/.local/share/chrome-tabs"
mkdir -p "$state"
changed=""

# Writes stdin to $1 if that changes the file.
write() {
  local content
  content=$(cat)
  if [[ $(cat "$1" 2>/dev/null) != "$content" ]]; then
    mkdir -p "$(dirname "$1")"
    echo "$content" >"$1"
    changed=1
  fi
}

key="$state/key.pem"
if [[ ! -f $key ]]; then
  (umask 077 && openssl genrsa -out "$key" 2048 2>/dev/null)
fi
# Chrome's id for an extension: the first half of its public key's SHA-256,
# written with a-p for 0-f.
id=$(openssl rsa -in "$key" -pubout -outform DER 2>/dev/null | sha256sum | cut -c1-32 | tr 0-9a-f a-p)

# Chrome only takes a .crx with a higher version than the one it has, so each
# repack gets the time as its version: 1.<year>.<month><day>.<hour><minute>.
digest=$(cat "$source"/* | sha256sum | cut -d' ' -f1)
if [[ $(cat "$state/source.sha256" 2>/dev/null) != "$digest" || ! -f $state/chrome-tabs.crx ]]; then
  version="1.$(date +%Y).$((10#$(date +%m%d))).$((10#$(date +%H%M)))"
  stage=$(mktemp -d)
  trap 'rm -rf "$stage"' EXIT
  cp -r "$source" "$stage/chrome-tabs"
  jq --arg version "$version" '.version = $version' "$source/manifest.json" >"$stage/chrome-tabs/manifest.json"
  # Its own profile, so it doesn't hand the job to the Chrome that is running.
  google-chrome-stable --user-data-dir="$stage/profile" --no-first-run \
    --pack-extension="$stage/chrome-tabs" --pack-extension-key="$key" >/dev/null 2>&1 || true
  [[ -f $stage/chrome-tabs.crx ]] || { echo "install-chrome-tabs: Chrome did not pack the extension" >&2; exit 1; }
  mv "$stage/chrome-tabs.crx" "$state/chrome-tabs.crx"
  chmod 644 "$state/chrome-tabs.crx"
  write "$state/updates.xml" <<EOF
<?xml version='1.0' encoding='UTF-8'?>
<gupdate xmlns='http://www.google.com/update2/response' protocol='2.0'>
  <app appid='$id'><updatecheck codebase='file://$state/chrome-tabs.crx' version='$version' /></app>
</gupdate>
EOF
  echo "$digest" >"$state/source.sha256"
  changed=1
fi

# ExtensionInstallForcelist and not ExtensionSettings, which Omarchy's own
# policy file sets: two files can't both set the same policy.
write "$state/policy.json" <<EOF
{
  "ExtensionInstallForcelist": ["$id;file://$state/updates.xml"]
}
EOF

# Chrome wants an absolute path to the host, so this is written and not linked.
write "$HOME/.config/google-chrome/NativeMessagingHosts/se.hector.chrome_tabs.json" <<EOF
{
  "name": "se.hector.chrome_tabs",
  "description": "Tabs in the Omarchy menu",
  "path": "$(cd "$here/../.." && pwd -P)/bin/chrome-tabs",
  "type": "stdio",
  "allowed_origins": ["chrome-extension://$id/"]
}
EOF

[[ -z $changed ]] || echo changed
