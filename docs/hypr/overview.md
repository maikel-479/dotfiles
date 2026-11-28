# Hyprland config overview

Source: `config/hypr/hyprland.lua`, live-linked to `~/.config/hypr` via
`home.nix` (`xdg.configFile."hypr"` with `mkOutOfStoreSymlink`). Hyprland
reads it live and reloads on save — no rebuild needed. The NixOS module
(`modules/desktop/hyprland.nix`) installs and launches Hyprland; Home
Manager only owns the config files.

Since Hyprland 0.55, hyprlang is deprecated in favour of Lua
(`hl.monitor`, `hl.config`, `hl.bind`, …). Ref:
https://wiki.hypr.land/Configuring/.

## Monitors

```lua
hl.monitor({ output = "", mode = "2560x1600@120.00Hz", position = "auto", scale = "1.25" })
```

Ref: https://wiki.hypr.land/Configuring/Basics/Monitors/. `output = ""`
matches the active monitor. For an external or weaker panel, change `mode`
here (the `1920x1080@144` fallback template was removed with the config
comments).

## Misc

```lua
hl.config({ misc = { force_default_wallpaper = 1, disable_hyprland_logo = true } })
```

`force_default_wallpaper`: `0` or `1` disables the anime mascot wallpapers;
`disable_hyprland_logo`: disables the random logo background.

## Module map

| File | Docs | Contents |
|---|---|---|
| `config/auto.lua` | `docs/hypr/input.md#autostart` | live session-target handler |
| `config/bind.lua` | `docs/hypr/bindings.md` | programs, `SUPER` bindings, workspaces, media keys |
| `config/env.lua` | `docs/hypr/env.md` | `AQ_*`, cursor, Qt/GTK/SDL backends |
| `config/look.lua` | `docs/hypr/look.md` | gaps, borders, decoration, animations, layouts |
| `config/permit.lua` | `docs/hypr/input.md#permissions` | screencopy/plugin permissions |
| `config/rules.lua` | `docs/hypr/rules.md` | window/workspace rules, tearing opt-in |
| `config/input.lua` | `docs/hypr/input.md#input` | keyboard, mouse, touchpad, gestures |
