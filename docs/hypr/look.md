# Hyprland look and feel

Source: `config/hypr/config/look.lua`. Ref:
https://wiki.hypr.land/Configuring/Basics/Variables/,
https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/,
https://wiki.hypr.land/Configuring/Layouts/.

## General

`gaps_in 1`, `gaps_out 20`, `border_size 1`,
`active_border rgba(33ccffee)→rgba(00ff99ee) @45°`,
`inactive_border rgba(595959aa)`. `resize_on_border = false` (no
drag-on-border resizing). `allow_tearing = false` — see the tearing
opt-in in `docs/hypr/rules.md` and
https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before
enabling. `layout = "master"`.

## Decoration

`rounding 10`, `rounding_power 2`. Opacity `1.0 / 1.0` (no transparency).
Shadow enabled (`range 4`, `render_power 3`; `color` commented out).
Blur enabled (`size 3`, `passes 1`, `vibrancy 0.1696`).

## Animations

`animations.enabled = true`. Curves: `easeOutQuint`, `easeInOutCubic`,
`linear`, `almostLinear`, `quick` (beziers) plus the `easy` spring
(`mass 1, stiffness 238.1191, dampening 24.21279333`). Per-leaf speeds
(`global, border, windows(In/Out), fade(In/Out), fade, layers(In/Out),
fadeLayers(In/Out), workspaces(In/Out), zoomFactor`) are tuned values —
adjust speeds, not the curve set, unless re-theming motion entirely.

## Layouts

- Dwindle: `preserve_split = true`.
  Ref: https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/.
- Master: `mfact 0.55` (master takes 55%), `new_status slave` (new
  windows join the stack; master stays put), `orientation left`, and
  `focus_master_on_close = true` — closing a slave drops focus back on
  master, keeping the `SUPER+G` core loop (see `docs/hypr/bindings.md`)
  where the hands already are.
  Ref: https://wiki.hypr.land/Configuring/Layouts/Master-Layout/.
- Scrolling: `fullscreen_on_one_column = true`.
  Ref: https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/.

## Smart gaps (commented template)

Ref: Workspace-Rules page. Uncomment to drop gaps on single-window
workspaces (`w[tv1]`, `f[1]` with matching `no-gaps-*` window rules
zeroing `border_size`/`rounding`).

## XWayland HiDPI (off)

Ref: https://wiki.hypr.land/configuring/extra/xwayland/.
`force_zero_scaling` removes pixelation on HiDPI by not scaling XWayland
windows, but each toolkit must then scale itself (e.g. `GDK_SCALE`). With
the fractional `1.25` scale in `hyprland.lua` there is no clean integer
`GDK_SCALE`, so this stays off unless XWayland apps look blurry.
