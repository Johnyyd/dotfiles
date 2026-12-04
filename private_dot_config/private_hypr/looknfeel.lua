-- Change the default Omarchy look'n'feel.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- hl.config({
--   general = {
--     -- No gaps between windows or borders.
--     gaps_in = 0,
--     gaps_out = 0,
--     border_size = 0,
--
--     -- Change to niri-like side-scrolling layout.
--     layout = "scrolling",
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- hl.config({
--   decoration = {
--     -- Use round window corners.
--     rounding = 8,
--
--     -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
--     dim_inactive = true,
--     dim_strength = 0.15,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.

-- macOS-style Liquid Glass, tuned for the Intel HD 5500: keep the vibrancy
-- and shadows, but use a lighter blur than the theme's size 8 / passes 4.
hl.config({
  animations = { enabled = true },
  decoration = {
    blur = {
      enabled = true,
      size = 4,
      passes = 2,
      new_optimizations = true,
      xray = false,
      ignore_opacity = true,
      noise = 0.0,
      contrast = 1.0,
      brightness = 0.9,
      vibrancy = 0.28,
      vibrancy_darkness = 0.12,
      popups = true,
    },
    shadow = {
      enabled = true,
      range = 18,
      render_power = 3,
      color = "rgba(0000001f)",
    },
  },
})

-- macOS Spaces-style horizontal slide, with soft window scale-in.
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 96%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3.2, bezier = "easeOutQuint", style = "popin 96%" })

-- macOS has no focus ring: windows are separated by gaps and shadows, not a
-- coloured border. The shadow stays as the only focus cue.
hl.config({
  general = { border_size = 0 },
  decoration = {
    active_opacity = 1.0,
    inactive_opacity = 0.98,
    dim_inactive = false,
  },
})

-- Frosted glass behind the macOS dock shelf, matching the glassy bar.
hl.layer_rule({
  match = { namespace = "^omarchy-dock$" },
  blur = true,
  ignore_alpha = 0.3,
})
