# Desktops

One folder per desktop. `desktop` in `ansible/group_vars/desktop.yml` names the
one a machine runs, and `desktop_links` in `ansible/group_vars/all.yml` lists
the files that get linked into `~/.config` for it. Configs every machine shares
(tmux, jj, starship, kanata, ghostty, the jjsync and squat_reminder units) stay in
`.config/` at the repo root.

## omarchy

Omarchy 4 (Lua Hyprland config, Quickshell bar). `desktop_links.omarchy` in
`ansible/group_vars/all.yml` links these, file by file:

- `hypr/*.lua` → `~/.config/hypr/`: my keybinds (`bindings.lua`, with the
  SUPER + letter app workspaces), Swedish layout with compose on caps, gaps,
  direct scanout, the xrandr primary for Wine/Proton, Steam on HDMI-A-1.
  `monitors.lua` is not linked: it is per machine, and Omarchy's scaling tool
  rewrites it.
- `hypr/hypridle.conf`: no lock, `display-off` after 5 min (keeps the HDMI
  screen off through its hotplug), suspend after 2 h. Omarchy 4's own idle can
  only start a screensaver and lock, so `setup.sh` turns those off and the
  services role enables `hypridle.service`.
- `omarchy/plugins/hector.bar`: Omarchy's bar drawn as islands with a margin,
  like my old waybar: Omarchy's bar plus `hector-bar.patch`. An Omarchy update
  can break it; the shell then logs "bar option hector.bar failed to load" and
  falls back to its own bar. `rebuild-bar.sh` makes it again from the installed
  bar and the patch. If the patch no longer applies it changes nothing: fix the
  patch against the new `Bar.qml` and run it again.
- `omarchy/plugins/hector.workspaces`: Omarchy's workspaces widget with named
  (letter) workspaces, as in my PR to Omarchy, listing only workspaces with
  windows and the one shown, in the accent colour. Changes are marked
  `hector:` in `Workspaces.qml`. Slot 9 is labelled "pappa".
- `hypr/pappa.lua`: pappa mode, for my dad. Slot 9 on every monitor floats,
  with titlebars that have close and minimize. SUPER + F12 runs `bin/pappa`,
  which switches to Hackerman with the shortcuts drawn on the background
  (made in `~/.cache/pappa`), shows slot 9 on both screens and keeps the dock
  out. Pressing it again goes back to gruvbox, N and B, with the dock hidden.
  Omarchy remembers a background per theme, so gruvbox keeps its own. The dock
  holds his apps (see `setup.sh`).
- `applications/{pappa,hector}.desktop` → `~/.local/share/applications/`:
  "Pappa" in the app menu (SUPER + Space), also found as "crille", runs
  `pappa on`, and "Hector" runs `pappa off`.
- Chrome tabs and favourite sites in SUPER + Space. Typing in the menu also
  finds every open tab and the sites in `sites.tsv`, by title or address,
  matched as fzf does ("githubomarchy" finds github.com/omacom/omarchy).
  Picking a tab jumps to its window. Picking a site jumps to a tab that
  already shows it, or opens it in the site's workspace. The parts:
  - `chrome-tabs/`: a Chrome extension that reports the open tabs.
    `install-chrome-tabs.sh` (run by `setup.sh`) packs it with a key made on
    this machine and writes a Chrome policy that installs it; the ansible
    dotfiles role copies the policy to `/etc/opt/chrome/policies/managed/`.
    After a change to the extension, re-run `setup.sh`. Chrome takes the new
    version within a few hours, or at once from `chrome://extensions`, Update.
  - `bin/chrome-tabs`: the extension's native messaging host, and the script
    the menu runs to list rows and open one. Chrome starts one host per
    profile; each keeps its tabs in `$XDG_RUNTIME_DIR/chrome-tabs/`.
  - `hector-menu.patch` + `rebuild-menu.sh`: the menu takes its rows from
    providers hardcoded in Omarchy's menu, so `rebuild-menu.sh` copies
    Omarchy's menu to `~/.config/omarchy/plugins/hector.menu` with a "tabs"
    provider patched in, and restarts the shell if that changed anything. It
    is also linked as a post-update hook, so the copy follows Omarchy. If the
    patch stops applying, a notification says so and the old copy stays.
  - `omarchy/extensions/omarchy-menu.jsonc` →
    `~/.config/omarchy/extensions/`: the "Tabs" row that uses the provider.
- The other open windows in SUPER + Space, last used first, from
  `bin/hypr-windows` through a "windows" provider in the same patch. Chrome's
  windows are left to the tabs.
  An app's row jumps to its window when the app is open, like the dock, and
  starts it once more with Shift held. So only an app with several windows
  gets a row per window.
- `tmux-theme.sh` → `~/.config/omarchy/hooks/theme-set.d/tmux-theme`: the tmux
  status bar in egel/tmux-gruvbox's layout, coloured from the current theme
  (`.config/tmux/theme.conf` is the gruvbox fallback and sources the result).
  nvim follows the theme by itself (`lua/plugins/omarchy_theme.lua` in the
  neovim-config repo).
- `starship-theme.sh` → `~/.config/omarchy/hooks/theme-set.d/starship-theme`:
  writes `~/.local/state/starship/starship.toml`, `.config/starship.toml` with
  its palette taken from the current theme. `.zshrc` sets `STARSHIP_CONFIG` to
  it when it exists, so off Omarchy the plain file (gruvbox) is used.
- `omarchy/themes/gruvbox/colors.toml` → `~/.config/omarchy/themes/gruvbox/`:
  an overlay with the original gruvbox palette; Omarchy 4's gruvbox is
  Gruvbox Material, which is more muted. Everything else comes from the stock
  theme.

Not links:

- `setup.sh` (run by the dotfiles role): points `~/.config/omarchy/shell.json`,
  which Omarchy rewrites, at `hector.bar` and `hector.workspaces`, and turns
  off its screensaver and lock. Also makes windows opaque (`omarchy hyprland
  window transparency opaque`), re-sets the current theme when an overlay has
  changed, and runs the tmux and starship hooks once. Pins Chrome, ChatGPT,
  Claude and Folio in the dock for pappa mode.
- `install-apps.sh` (run by `bootstrap.sh`): Chrome, ChatGPT and Claude
  through `omarchy install`, which asks for sudo itself.

Rules for the port:

- Link single files where Omarchy also writes (`~/.config/hypr`,
  `systemd/user`, `~/.config/omarchy`), never the whole directory.
- Check in only files I changed. The rest belongs to Omarchy.
- Put nothing in Omarchy's install directory.

## hyprland

My own Hyprland setup from before Omarchy, with its theme switcher
(`theme/`), wallpapers, waybar, wofi and kitty. No machine has run it since the
move to Omarchy, so expect repairs.

### Screenshots
![Screenshot 1](../docs/gruvbox.png)
![Screenshot 2](../docs/tokyo-night.png)
![Screenshot 2](../docs/tokyo-night-firefox.png)

### Theme switcher
Doing SUPER + , opens the theme switcher, it currently has 4 themes (perhaps more if i haven't updated this text). It is integrated with:
- kitty
- swww (wallpaper app)
- hyprland (borders and stuff)
- waybar
- tmux
- neovim
- firefox (changes the background in new tabs)
- starship

All the theme switcher scripts can be found in the `hyprland/theme/` directory, most of the scripts are simple and just modify some config file.
You need to start neovim with --listen themelistener each time if you want active sessions to switch automatically. You can do that like this:

```bash
nvim_random_listen() {
    local random_number=$(od -An -N2 -i /dev/random | tr -d ' ')
    local server_name="/tmp/themelistener${random_number}"
    nvim --listen "$server_name" "$@"
}

# Alias the nvim command to use the function
alias nvim="nvim_random_listen"
```

#### Background switcher
You can also switch background style with SUPER + . (dot).

It checks what folders exists in the theme background folder, for example wallpapers/tokyo-night/real and lets you choose between them.

To get a new background of the same style use SUPER + -

### Controls
Move around with SUPER + hjkl or SUPER + arrow keys.

Move workspace with SUPER + 1-9 or SUPER + one of many letters to enter a programs workspace,

for example SUPER + n will allways to to a terminal and SUPER + i to Google Chrome

You can see the rest in the hyprland config
