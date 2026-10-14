-- See docs/hypr/input.md (permissions).
-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

hl.permission({ binary = "/run/current-system/sw/bin/grim", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/run/current-system/sw/libexec/xdg-desktop-portal-hyprland", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/run/current-system/sw/bin/hyprpm", type = "plugin", mode = "allow" })
