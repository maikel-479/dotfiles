# Hyprland input, permissions, autostart

Sources: `config/hypr/config/input.lua`, `config/hypr/config/permit.lua`,
`config/hypr/config/auto.lua`.

## Input

Ref: https://wiki.hypr.land/Configuring/Basics/Variables/
(`input:`), https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/,
Gestures page.

- Keyboard `us`, empty variant/model/options/rules. `follow_mouse 1`,
  `sensitivity 0` (range `-1.0–1.0`, `0` = unmodified).
- Touchpad `natural_scroll false`.
- Gesture: 3 fingers horizontal → `workspace` (swipe between workspaces).
- Per-device example `epic-mouse-v1`, `sensitivity -0.5` — retarget `name`
  to `hyprctl devices` output.

## Permissions

Ref: https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/.
Permission changes require a Hyprland **restart**, not reload, for
security reasons. `ecosystem.enforce_permissions` stays commented (off).

Allowed: `grim` + `xdg-desktop-portal-hyprland` for `screencopy`
(screenshots/screencast in `bind.lua`), `hyprpm` for `plugin`.

## Autostart

Ref: https://wiki.hypr.land/Configuring/Basics/Autostart/. Currently a
template only — uncomment and adapt the `hyprland.start` handler for
notification daemons, status bars, or launch-on-login apps
(`nm-applet`, `waybar & hyprpaper & firefox` in the example).
