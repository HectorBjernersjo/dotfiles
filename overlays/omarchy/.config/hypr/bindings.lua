-- Personal keybindings, loaded after Omarchy's defaults.
-- o.rebind replaces an Omarchy default on the same key; the comment says what it was.
-- See all bindings: omarchy menu keybindings --print

local browser = "omarchy-launch-browser"

-- ---------------------------------------------------------------------------
-- Named app workspaces: SUPER + letter jumps there (launching the app if the
-- workspace is empty), SUPER + SHIFT + letter moves the window there.
-- ---------------------------------------------------------------------------
local MAIN = "HDMI-A-1"
local SIDE = "desc:Dell Inc. DELL 1901FP"

local app_workspaces = {
  -- key, monitor, command when empty (nil = none), what Omarchy had on SUPER+key
  { "A", MAIN, "xdg-terminal-exec" },               -- was: Select all
  { "R", MAIN, nil },
  { "E", MAIN, "code" },
  { "O", MAIN, "obsidian" },                        -- was: Pop window out
  { "I", MAIN, browser },
  { "N", MAIN, "xdg-terminal-exec" },
  { "S", MAIN, "spotify" },                         -- was: Toggle scratchpad
  { "M", MAIN, browser .. " --new-window https://mail.one.com/mail/INBOX/1/" }, -- was: Minimize
  { "G", MAIN, "gimp" },
  { "X", MAIN, "nautilus" },                        -- was: Universal cut
  { "B", SIDE, browser },
  { "D", SIDE, "discord" },
  { "Y", SIDE, browser .. " --new-window https://youtube.com/" },
  { "C", SIDE, browser .. " --new-window https://chatgpt.com" }, -- was: Universal copy
}

for _, ws in ipairs(app_workspaces) do
  local key, monitor, command = ws[1], ws[2], ws[3]
  local name = "name:" .. key
  local rule = { workspace = name, monitor = monitor }
  if command then
    rule.on_created_empty = o.launch(command)
  end
  hl.workspace_rule(rule)

  o.rebind("SUPER + " .. key, "Workspace " .. key, hl.dsp.focus({ workspace = name }))
  o.rebind("SUPER + SHIFT + " .. key, "Move window to workspace " .. key, hl.dsp.window.move({ workspace = name }))
end

-- ---------------------------------------------------------------------------
-- Windows
-- ---------------------------------------------------------------------------
o.bind("ALT + F4", "Close window", hl.dsp.window.close())
o.rebind("SUPER + U", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.rebind("SUPER + P", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" })) -- was: Pseudo window
o.rebind("SUPER + V", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" })) -- was: Universal paste

-- Vim-style focus and move (arrows keep Omarchy's focus/swap).
local dirs = { H = "l", J = "d", K = "u", L = "r" }
for key, dir in pairs(dirs) do
  o.rebind("SUPER + " .. key, "Focus " .. dir, hl.dsp.focus({ direction = dir })) -- J was: Toggle split, K: Keybindings, L: Cycle layout
  o.rebind("SUPER + SHIFT + " .. key, "Move window " .. dir, hl.dsp.window.move({ direction = dir }))
end

-- Resize with SUPER + CTRL + hjkl.
-- (SUPER+CTRL+L was Lock system, SUPER+CTRL+H was Hardware menu; lock is still in SUPER+ESCAPE.)
o.rebind("SUPER + CTRL + H", "Shrink window width", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
o.rebind("SUPER + CTRL + L", "Grow window width", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
o.rebind("SUPER + CTRL + J", "Grow window height", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))
o.rebind("SUPER + CTRL + K", "Shrink window height", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))

-- Move the current workspace to the monitor on the left/right.
o.rebind("SUPER + CTRL + SHIFT + H", "Move workspace to left monitor", o.workspaces.move_to_monitor("l"))
o.rebind("SUPER + CTRL + SHIFT + L", "Move workspace to right monitor", o.workspaces.move_to_monitor("r"))
