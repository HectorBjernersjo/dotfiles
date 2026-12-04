#!/usr/bin/env bash
# Fresh-machine entrypoint. Installs git + ansible, gets the repo, then runs the
# playbook for the detected profile. Safe to re-run.
#
#   Usage:  ./bootstrap.sh [wsl|desktop] [-- extra ansible-playbook args]
#   Examples:
#     ./bootstrap.sh                 # auto-detect profile
#     ./bootstrap.sh desktop         # force desktop profile
#     ./bootstrap.sh wsl -- --tags dotfiles   # fast partial rerun
set -euo pipefail

REPO="$HOME/dotfiles"
REPO_URL="https://github.com/HectorBjernersjo/dotfiles"

# --- args ------------------------------------------------------------------
PROFILE=""
EXTRA_ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    wsl|desktop) PROFILE="$1"; shift ;;
    --) shift; EXTRA_ARGS=("$@"); break ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

# --- detect distro ---------------------------------------------------------
# shellcheck disable=SC1091
. /etc/os-release
DISTRO_ID="${ID:-unknown}"
# Derivatives (e.g. Omarchy: ID=omarchy, ID_LIKE=arch) report their parent in ID_LIKE.
DISTRO_LIKE="${ID_LIKE:-}"

install_prereqs() {
  echo ">> Installing git + ansible via the system package manager..."
  case " $DISTRO_ID $DISTRO_LIKE " in
    *" arch "*)
      sudo pacman -Sy --noconfirm --needed git ansible github-cli ;;
    *" debian "*|*" ubuntu "*|*" linuxmint "*|*" pop "*)
      sudo apt-get update && sudo apt-get install -y git ansible ;;
    *" fedora "*|*" rhel "*|*" centos "*)
      sudo dnf install -y git ansible ;;
    *)
      echo "Unsupported distro '$DISTRO_ID'. Install git + ansible manually, then re-run." >&2
      exit 1 ;;
  esac
}

command -v git >/dev/null 2>&1 && command -v ansible-playbook >/dev/null 2>&1 || install_prereqs

# --- get the repo ----------------------------------------------------------
# Plain git, not jj: jj isn't installed yet at this point. The toolchains role
# colocates this repo (`jj git init --colocate`) once jj is in place.
if [ ! -d "$REPO/.git" ]; then
  echo ">> Cloning dotfiles to $REPO..."
  git clone "$REPO_URL" "$REPO"
fi

# --- galaxy collections ----------------------------------------------------
echo ">> Installing required Ansible collections..."
ansible-galaxy collection install -r "$REPO/ansible/requirements.yml"

# --- pick profile ----------------------------------------------------------
if [ -z "$PROFILE" ]; then
  if grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null || [ -n "${WSL_DISTRO_NAME:-}" ]; then
    PROFILE="wsl"
  else
    PROFILE="desktop"
  fi
fi
echo ">> Using profile: $PROFILE"

# --- GitHub login ----------------------------------------------------------
# Up front, so the playbook can clone the private repos in the same run. The
# extra scope lets the github role upload this machine's SSH key.
if command -v gh >/dev/null 2>&1 && ! gh auth status >/dev/null 2>&1; then
  echo ">> Logging in to GitHub..."
  gh auth login -h github.com -p https -w -s admin:public_key \
    || echo ">> GitHub login skipped. Private repos will not clone; re-run after 'gh auth login'."
fi

# --- run -------------------------------------------------------------------
cd "$REPO/ansible"
ansible-playbook -i "inventory/${PROFILE}.yml" site.yml --ask-become-pass "${EXTRA_ARGS[@]}"

# --- Omarchy apps ----------------------------------------------------------
# Omarchy's installers ask for sudo themselves, so they run here in the
# terminal rather than inside the playbook.
if [ ${#EXTRA_ARGS[@]} -eq 0 ] && command -v omarchy >/dev/null 2>&1; then
  echo ">> Installing apps through Omarchy's installers..."
  "$REPO/desktops/omarchy/install-apps.sh" || echo ">> Some Omarchy apps failed; re-run desktops/omarchy/install-apps.sh later."
fi

# --- secrets ---------------------------------------------------------------
# The age keys come out of Bitwarden. Runs after the
# playbook because that is what installs bw (npm) and links the zsh config that
# puts it on PATH. Existing files are never overwritten.
if [ ${#EXTRA_ARGS[@]} -eq 0 ]; then
  echo ">> Fetching secrets from Bitwarden (Ctrl-C to skip)..."
  zsh -ic 'bw-secrets pull' || echo ">> Secrets not fetched. Run 'bw-secrets pull' later."
fi
