-- Pappa's workspace: slot 9 on every monitor (ids 9, 19, 29, 39 in Omarchy's
-- blocks of ten per monitor) floats, so windows get titlebars with close and
-- minimize and can be dragged between the screens. hector.workspaces labels
-- slot 9 "pappa" in the bar. bin/pappa shows it on every monitor with the dock
-- out, and goes back.
--
-- Not a named workspace (`name:pappa`): Omarchy's floating mode only takes
-- numbered ones, and the bar mixes up workspaces that share a Hyprland name.

-- Defines o.workspace_mode, which Omarchy loads only after this file.
require("default.hypr.workspace-modes")

for block = 0, 3 do
  local id = tostring(block * o.workspaces.slots + 9)
  o.workspace_mode({ workspace = id, mode = "floating" })
end

o.bind("SUPER + F12", "Pappa mode on/off", os.getenv("HOME") .. "/dotfiles/bin/pappa")
