-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

hl.permission({ binary = "/run/current-system/sw/bin/grim", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/run/current-system/sw/libexec/xdg-desktop-portal-hyprland", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/run/current-system/sw/bin/hyprpm", type = "plugin", mode = "allow" })
