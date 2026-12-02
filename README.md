# My Dotfiles
## Installation
Provisioned with **Ansible**. Works on Arch today (Debian/Fedora scaffolding is in place but unverified).

There are two profiles:
- **wsl** is CLI/dev tooling only (zsh, tmux, nvim, cargo, uv, dotnet, fnm…)
- **desktop** is everything above plus GUI packages, kanata, and the configs of one desktop from `desktops/`

`desktop` in `ansible/group_vars/desktop.yml` picks which desktop to link, and
`desktop_links` in `ansible/group_vars/all.yml` lists what each one links. See
`desktops/README.md`.

### Fresh machine
```bash
git clone https://github.com/HectorBjernersjo/dotfiles ~/dotfiles
~/dotfiles/ansible/bootstrap.sh            # auto-detects wsl vs desktop
```
`bootstrap.sh` installs git + ansible, installs the required
Galaxy collections, then runs the playbook. Force a profile with
`bootstrap.sh desktop`, or pass through args like
`bootstrap.sh wsl -- --tags dotfiles` for a fast partial run.

### Re-running / partial runs
```bash
cd ~/dotfiles/ansible
ansible-playbook -i inventory/wsl.yml site.yml --ask-become-pass            # full
ansible-playbook -i inventory/wsl.yml site.yml --ask-become-pass --tags dotfiles
```
The playbook is idempotent — re-running only changes what drifted.

### GitHub auth, projects & secrets
`bootstrap.sh` runs `gh auth login` before the playbook, so auth to GitHub is
HTTPS via the `gh` credential helper (wired in `.gitconfig`). The `github` role
generates one SSH key per machine (`~/.ssh/id_ed25519`) and uploads its public
half to GitHub. The `projects` role installs `jjsync` and lets `jjsync bootstrap`
clone every repo in `.config/jjsync/config.json`, workspaces included.

The two age keys live in Bitwarden as secure
notes named `dotfiles: <path>`. `bin/bw-secrets` holds the list of paths:
`bw-secrets push` uploads them from a machine that has them, and `bootstrap.sh`
ends with `bw-secrets pull` to write them back out.

### jj & jjsync
Every repo here is a **colocated jj repo** (`.jj/` next to `.git/`) — this one,
the nvim config, and everything jjsync clones. `jjsync` then pushes
working-copy snapshots to `refs/jj-sync/*` on a 60s user timer so work follows
me between machines; `~/.config/jjsync/config.json` lists the repos it watches,
and `jjsync status` shows the timer and per-repo state. Add a repo with
`jjsync init` from inside it.

Dotfiles are symlinked into place by the `dotfiles` role (no more `stow`). Any
pre-existing real file at a link target is moved aside to `<file>.dotfiles-bak`
before the symlink is created.

## Layout
- `ansible/` is the provisioning (see above)
- `.config/`, `.zshrc`, `.gitconfig`, `.ssh/` are the dotfiles every machine gets, symlinked by the `dotfiles` role
- `desktops/` holds one folder per desktop: `omarchy/` and my older `hyprland/` setup with its theme switcher and wallpapers
- `bin/` holds scripts on PATH (`bin/work/` holds work-specific ones)
- `windows/` is AutoHotkey/GlazeWM/Rio config for the Windows host (copies, not symlinks, see `windows/README.md`)
- `docs/` holds screenshots
