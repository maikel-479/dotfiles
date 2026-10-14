-- See docs/hypr/env.md.
-- hl.env("HYPRLAND_TRACE", "1")
-- hl.env("HYPRLAND_NO_RT", "1")
-- hl.env("HYPRLAND_NO_SD_NOTIFY", "1")
-- hl.env("HYPRLAND_NO_SD_VARS", "1")
-- hl.env("HYPRLAND_CONFIG", os.getenv("HOME") .. "/.config/hypr/hyprland.lua")

-- hl.env("AQ_TRACE", "1")
hl.env("AQ_DRM_DEVICES", "/dev/dri/intel-igpu:/dev/dri/nvidia-dgpu")
-- hl.env("AQ_FORCE_LINEAR_BLIT", "0")
-- hl.env("AQ_MGPU_NO_EXPLICIT", "1")
-- hl.env("AQ_NO_MODIFIERS", "1")
-- hl.env("AQ_NO_KMS_REQUIREMENT", "1")
-- hl.env("AQ_NO_ATOMIC", "1")

-- hl.env("XCURSOR_THEME", "MyCursorTheme")
hl.env("XCURSOR_SIZE", "24")
-- hl.env("HYPRCURSOR_THEME", "MyHyprcursorTheme")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- hl.env("GTK_THEME", "yourVeryPrettyTheme")

hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
