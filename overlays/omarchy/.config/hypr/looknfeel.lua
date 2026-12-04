-- Personal look'n'feel overrides, loaded after Omarchy's defaults.
hl.config({
  general = {
    -- No gap at the top (the bar sits there), 8px elsewhere.
    gaps_out = { top = 0, right = 8, bottom = 8, left = 8 },
  },

  -- Send fullscreen windows (e.g. games) straight to the display, no compositing.
  render = {
    direct_scanout = true,
  },
})
