#!/usr/bin/env bash
# Apps that go through Omarchy's own installers rather than the package lists:
# they set up more than the package (Chrome's flags, policies and theme) or come
# from Omarchy's repo (ChatGPT). The installers ask for sudo themselves, so this
# runs from bootstrap.sh in the terminal, not from Ansible. Skips what is there.
set -uo pipefail

command -v omarchy >/dev/null || exit 0

# Chrome: the package alone isn't enough, the policies dir marks Omarchy's setup.
[[ -d /etc/opt/chrome/policies/managed ]] || omarchy install browser chrome
# ChatGPT (OpenAI's desktop app with Codex).
pacman -Q openai-codex-desktop >/dev/null 2>&1 || omarchy install ai chatgpt
# Claude desktop, for pappa mode (bin/pappa).
pacman -Q claude-desktop >/dev/null 2>&1 || omarchy install ai claude
