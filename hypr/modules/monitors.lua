------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- laptop screen --
hl.monitor({
  output   = "eDP-1",
  mode     = "1920x1080@120",
  position = "auto",
  scale    = "1.25",
  bitdepth = 8,
  cm       = "srgb",
  vrr      = 1
})

-- mirror display --
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = 1,
  mirror = "eDP-1",
  vrr      = 2
  
})

-- unscale XWayland
hl.config({
  xwayland = {
    force_zero_scaling = true
  }
})
