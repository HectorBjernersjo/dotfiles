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
  { "S", MAIN, nil },                               -- was: Toggle scratchpad
  { "M", MAIN, browser .. " --new-window https://mail.one.com/mail/INBOX/1/" }, -- was: Minimize
  { "G", MAIN, "gimp" },
  { "X", MAIN, "folio" },                           -- was: Universal cut
  { "B", SIDE, browser },
  { "D", SIDE, "discord" },
  { "Y", SIDE, browser .. " --new-window https://youtube.com/" },
  { "C", SIDE, browser .. " --new-window https://chatgpt.com" }, -- was: Universal copy
}

-- Not on_created_empty: Hyprland places a window by the process that launched
-- it, and an app that is already running (Chromium, Ghostty) opens the new
-- window from its first process, so it lands wherever that one was started.
-- Instead, launching marks the workspace as waiting, and the next window to
-- open within a few seconds is moved there, whichever process it came from.
local waiting = nil -- { workspace = "name:X", expires = <os.time()> }

hl.on("window.open", function(window)
  if not waiting then
    return
  end
  local target = waiting
  waiting = nil
  if os.time() > target.expires or not window or not window.address then
    return
  end
  local address = "address:" .. window.address
  hl.dispatch(hl.dsp.window.move({ workspace = target.workspace, follow = false, window = address }))
  hl.dispatch(hl.dsp.focus({ window = address }))
end)

local function app_workspace(name, command)
  return function()
    hl.dispatch(hl.dsp.focus({ workspace = name }))
    if command and #(hl.get_workspace_windows(name) or {}) == 0 then
      waiting = { workspace = name, expires = os.time() + 10 }
      hl.exec_cmd(o.launch(command))
    end
  end
end

for _, ws in ipairs(app_workspaces) do
  local key, monitor, command = ws[1], ws[2], ws[3]
  local name = "name:" .. key
  hl.workspace_rule({ workspace = name, monitor = monitor })

  o.rebind("SUPER + " .. key, "Workspace " .. key, app_workspace(name, command))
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

-- ---------------------------------------------------------------------------
-- Capture, on top of Omarchy's PRINT / SUPER+CTRL+PRINT
-- ---------------------------------------------------------------------------
o.bind("CTRL + ALT + S", "Screenshot", "omarchy-capture-screenshot")
o.bind("CTRL + ALT + T", "Extract text (OCR) from screenshot", "omarchy-capture-text")
