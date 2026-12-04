-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Fallback for any other display.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Desktop: ViewSonic 1440p on HDMI, old Dell 1280x1024 on DisplayPort.
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1.25 })
hl.monitor({ output = "desc:Dell Inc. DELL 1901FP", mode = "preferred", position = "auto", scale = 1 })

-- Low-res screens: keep GTK at 1x.
hl.env("GDK_SCALE", "1")
