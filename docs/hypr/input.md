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
security reasons. `ecosystem.enforce_permissions` is not set, so the
default applies.

Allowed: `grim` + `xdg-desktop-portal-hyprland` for `screencopy`
(screenshots/screencast in `bind.lua`), `hyprpm` for `plugin`.

## Autostart

Ref: https://wiki.hypr.land/Configuring/Basics/Autostart/. No
launch-on-login app template is kept in the file (notification daemons,
status bars, `nm-applet`, `waybar & hyprpaper & firefox` were examples);
add `hl.exec_cmd` calls to the handler below if needed.

The `hyprland.start` handler is **live** for one purpose: starting
`nixos-fake-graphical-session.target`, which is what activates
`graphical-session.target` and with it
`xdg-desktop-portal.service`. The handler is not a launcher — it issues
`systemctl --user start nixos-fake-graphical-session.target` and imports
the session environment so the portal selects the Hyprland backend. The
target is inactive otherwise, so the portal never starts and Zed cannot
open files. Use the *fake* target: `graphical-session.target` itself
carries `RefuseManualStart=yes` and refuses a direct start. See
`docs/troubleshooting.md` for the full diagnosis. Do not remove the
handler.
