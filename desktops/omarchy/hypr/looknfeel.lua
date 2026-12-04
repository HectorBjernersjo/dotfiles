-- Personal look'n'feel overrides, loaded after Omarchy's defaults.
hl.config({
  general = {
    -- 8px between windows and the screen edges, the bar included.
    gaps_out = 8,
  },

  -- Send fullscreen windows (e.g. games) straight to the display, no compositing.
  render = {
    direct_scanout = true,
  },
})
