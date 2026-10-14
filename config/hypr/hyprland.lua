------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "",
    mode     = "2560x1600@120.00Hz",
    -- mode     = "1920x1080@144",
    position = "auto",
    scale    = "1.25",
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true, -- If true disables the random hyprland logo / anime girl background. :(
    },
})

require("config.auto")
require("config.bind")
require("config.env")
require("config.look")
require("config.permit")
require("config.rules")
require("config.input")
