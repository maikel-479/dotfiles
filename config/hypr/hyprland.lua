-- See docs/hypr/overview.md.
hl.monitor({
    output   = "",
    mode     = "2560x1600@120.00Hz",
    -- mode     = "1920x1080@144",
    position = "auto",
    scale    = "1.25",
})

hl.config({
    misc = {
        force_default_wallpaper = 1,
        disable_hyprland_logo   = true,
    },
})

require("config.auto")
require("config.bind")
require("config.env")
require("config.look")
require("config.permit")
require("config.rules")
require("config.input")
