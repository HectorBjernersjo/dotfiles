# Desktops

One folder per desktop. `desktop` in `ansible/group_vars/desktop.yml` names the
one a machine runs, and `desktop_links` in `ansible/group_vars/all.yml` lists
the files that get linked into `~/.config` for it. Configs every machine shares
(tmux, jj, starship, kanata, the jjsync and squat_reminder units) stay in
`.config/` at the repo root.

## omarchy

Written against Omarchy 3.8. `desktop_links.omarchy` is empty, so Ansible links
nothing from here. Omarchy 4 replaced waybar, hyprlock and hypridle with its
own shell and moved the Hyprland config to Lua, so these files are the list of
what to port, not something to link over a fresh install.

- `hypr/` has my keybinds (`bindings.conf`) and fixes: Swedish layout with
  compose on caps, `display-off` on idle for the HDMI screen, the xrandr
  primary for Wine/Proton, Steam on HDMI-A-1.
- `waybar/` is my bar, a full copy that diverged from the stock one.
- `ghostty/`, `kitty/` and `xdg-terminals.list` make Ghostty the terminal.
- `systemd/user/` has the units I added on top of Omarchy's.
- `omarchy/hooks/theme-set` switches the nvim theme when Omarchy switches.
- `omarchy/themes/*/tmux.conf` are tmux themes per Omarchy theme. On 3.8 they
  sat inside Omarchy's own theme folders, and nothing loads them yet.

Rules for the port:

- Link single files where Omarchy also writes (`systemd/user`,
  `~/.config/omarchy`), never the whole directory.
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
