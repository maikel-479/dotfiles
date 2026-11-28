# Hyprland bindings

Source: `config/hypr/config/bind.lua`. Ref:
https://wiki.hypr.land/Configuring/Core/Binds/,
https://wiki.hypr.land/Configuring/Layouts/Master-Layout/.

`mainMod = "SUPER"` (Windows key).

## Programs

| Var | Binary | Notes |
|---|---|---|
| `browser` | `zen-beta` | Zen Browser beta |
| `editor` | `zeditor` | Zed launcher |
| `terminal` | `kitty` | |
| `fileManager` | `dolphin` | Plasma file manager |
| `menu` | `hyprlauncher` | installed via `modules/desktop/hyprland.nix` |
| `lock` | `hyprlock` | takes no args |

## Launchers and windows

- `SUPER+return / E / N / B / space` — terminal, file manager, editor,
  browser, menu.
- `SUPER+Q` close (graceful), `SUPER+SHIFT+Q` kill (SIGKILL), `SUPER+M`
  exit Hyprland.
- `SUPER+V` float toggle, `F` fullscreen, `SHIFT+F` maximized,
  `P` pseudo-tile, `C` center.

## Focus and move

Arrows or vim keys, `SHIFT` moves the window instead of focusing:

`SUPER+H/J/K/L` and arrows → `focus(left/down/up/right)`;
`SUPER+SHIFT+…` → `window.move(…)`.

## Master layout (core loop)

`G` promotes a window to master (xmonad-style, focus follows into
master); `SHIFT+G` flip-flops between master and the previous window.

| Bind | Layout call | Effect |
|---|---|---|
| `SUPER+Tab / SHIFT+Tab` | `cyclenext / cycleprev` | focus next/previous in layout |
| `SUPER+G` | `swapwithmaster master` | promote to master, take focus |
| `SUPER+SHIFT+G` | `focusmaster previous` | master ↔ last-window toggle |
| `SUPER+I / SHIFT+I` | `addmaster / removemaster` | master count ±1 |
| `SUPER+O` | `orientationnext` | rotate master placement |
| `SUPER+SHIFT+O` | `orientationcenter` | centered focus layout |
| `SUPER+CTRL+J/K` | `rollnext / rollprev` | rotate stack, focus stays on master — read docs in master while typing in master |
| `SUPER+CTRL+H/L` | `mfact ∓0.05` | nudge master ratio |
| `SUPER+CTRL+1/2/3` | `mfact exact 0.50/0.65/0.80` | pair (even) / focus (master dominates) / present (stack = sidebar) |

Defaults live in `look.lua` (`mfact 0.55`, `orientation left`,
`focus_master_on_close`); `new_status` is left at its default.
Workspace 2 pins
`orientation top` in `rules.lua`.

## Workspaces

- `SUPER+[0-9]` focus workspace; `SUPER+SHIFT+[0-9]` move window there
  (`10 → key 0`).
- Scratchpad: `SUPER+S` toggles `special:magic`,
  `SUPER+SHIFT+S` moves the window there.
- `SUPER+scroll` cycles workspaces (`e+1 / e-1`).
- Mouse: `SUPER+LMB` drag, `SUPER+RMB` resize (`mouse = true`).

## Session, screenshots, keys

- `SUPER+SHIFT+R` → `hyprctl reload`. `hl.dsp.reload_config()` only
  exists on latest git; v0.56.2 needs `hyprctl`.
- `SUPER+ALT+L` → `hyprlock`.
- `Print` → region screenshot (`grim -g "$(slurp)"`), `SHIFT+Print` →
  fullscreen; both `mkdir -p ~/Pictures/Screenshots` first.
- Laptop keys (`locked = true, repeating = true` where held):
  `XF86AudioRaise/Lower/Mute/MicMute` via `wpctl`, `XF86MonBrightness*`
  via `brightnessctl -e4 -n2` (binaries from `hyprland.nix`).
- `XF86AudioNext/Pause/Play/Prev` via `playerctl` (`locked = true`).
