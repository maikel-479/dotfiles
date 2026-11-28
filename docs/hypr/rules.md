# Hyprland window and workspace rules

Source: `config/hypr/config/rules.lua`. Ref:
https://wiki.hypr.land/Configuring/Basics/Window-Rules/,
https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/,
https://wiki.hypr.land/Configuring/Layouts/Master-Layout/.

## Active rules

- `suppress-maximize-events` (`match class .*`, `suppress_event maximize`)
  — ignores maximize requests from all apps. It can be disabled with
  `suppressMaximizeRule:set_enabled(false)` to test native maximize
  behaviour; the toggle line is not kept in the file.
- `fix-xwayland-drags` — `no_focus true` on empty-class/title floating
  non-fullscreen unpinned XWayland windows; fixes dragging issues.
- `move-hyprland-run` (`class hyprland-run`, `float true`,
  `move 20 monitor_h-120`) — floats the runner above the bottom bar.
- Workspace `2`: `layout_opts orientation top` — wide master on top suits
  code (editor above, terminals in a row below); centered master suits
  focused writing/review. Retarget the numbers to your own layout.

## Not currently configured

These were kept as commented templates and were removed with them; add
them back here if needed:

- Layer rule `no-anim-overlay` (`namespace ^my-overlay$`, `no_anim true`)
  with a `set_enabled(false)` toggle — for overlays that shouldn't
  animate.
- Workspace `3` centered orientation — the writing/review counterpart to
  workspace 2.
- Screen tearing opt-in per game
  (https://wiki.hypr.land/configuring/extra/tearing/): requires master
  toggle `general.allow_tearing = true` (currently `false` in `look.lua`).
  Tearing applies only when the game is fullscreen and the sole visible
  thing on that monitor. If a tearing game freezes instead of tearing,
  the GPU driver lacks support — not a Hyprland bug.
