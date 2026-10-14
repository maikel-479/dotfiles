-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

-- Hyprland
-- Only uncomment these for debugging or overrides. In particular, keep the
-- HYPRLAND_NO_SD_* vars commented: this session runs under UWSM/systemd
-- (see modules/desktop/hyprland.nix) and they would break
-- graphical-session.target integration.
-- Enables more verbose logging.
-- hl.env("HYPRLAND_TRACE", "1")
-- Disables realtime priority setting by Hyprland.
-- hl.env("HYPRLAND_NO_RT", "1")
-- If systemd, disables the sd_notify calls.
-- hl.env("HYPRLAND_NO_SD_NOTIFY", "1")
-- Disables management of variables in systemd and D-Bus activation environments.
-- hl.env("HYPRLAND_NO_SD_VARS", "1")
-- Redundant: Hyprland already loads this file by default.
-- hl.env("HYPRLAND_CONFIG", os.getenv("HOME") .. "/.config/hypr/hyprland.lua")

-- Aquamarine
-- Enables trace logging (very verbose).
-- hl.env("AQ_TRACE", "1")
-- Primary renderer first: the Intel iGPU renders the desktop (battery life,
-- matches PRIME offload in modules/desktop/nvidia.nix); the NVIDIA dGPU stays
-- available for offload and for external monitors wired to it. Uses stable
-- udev symlinks (see services.udev.extraRules in modules/desktop/nvidia.nix)
-- because /dev/dri/card* numbers change across boots, and the by-path names
-- contain colons, which clash with the ':' separator used here.
hl.env("AQ_DRM_DEVICES", "/dev/dri/intel-igpu:/dev/dri/nvidia-dgpu")
-- Workarounds below: only enable if you hit the specific issue they describe.
-- Disables forcing linear explicit modifiers on Multi-GPU buffers to potentially workaround NVIDIA issues.
-- hl.env("AQ_FORCE_LINEAR_BLIT", "0")
-- Disables passing of explicit fences for multi-GPU scanouts.
-- hl.env("AQ_MGPU_NO_EXPLICIT", "1")
-- Disables modifiers for DRM buffers.
-- hl.env("AQ_NO_MODIFIERS", "1")
-- Headless/vGPU only. Not applicable: this machine has real display outputs.
-- hl.env("AQ_NO_KMS_REQUIREMENT", "1")
-- (HEAVILY NOT RECOMMENDED) Disable atomic modesetting.
-- hl.env("AQ_NO_ATOMIC", "1")

-- Mouse cursor
-- Set your cursor theme. The theme needs to be installed and readable by your user.
-- hl.env("XCURSOR_THEME", "MyCursorTheme")
-- Set cursor size.
hl.env("XCURSOR_SIZE", "24")
-- Check the hyprcursor page for information about hyprcursor.
-- hl.env("HYPRCURSOR_THEME", "MyHyprcursorTheme")
hl.env("HYPRCURSOR_SIZE", "24")

-- Qt
-- Tells Qt based applications to pick your theme from qt6ct.
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
-- Enables automatic scaling, based on the monitor's pixel density.
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
-- Disables window decorations on Qt applications.
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- GTK
-- Set a GTK theme manually, for those who want to avoid appearance tools such as lxappearance or nwg-look.
-- hl.env("GTK_THEME", "yourVeryPrettyTheme")

-- GUI toolkits' backend
-- GTK: Use Wayland if available; if not, try X11 and then any other GDK backend.
hl.env("GDK_BACKEND", "wayland,x11,*")
-- Qt: Use Wayland if available, fall back to X11 if not.
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
-- Run SDL2 applications on Wayland. Remove or set to x11 if games that provide
-- older versions of SDL cause compatibility issues.
hl.env("SDL_VIDEODRIVER", "wayland")
-- Clutter package already has Wayland enabled, this variable will force Clutter
-- applications to try and use the Wayland backend.
hl.env("CLUTTER_BACKEND", "wayland")
