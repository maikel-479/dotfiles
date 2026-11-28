# Hyprland environment

Source: `config/hypr/config/env.lua`. Ref:
https://wiki.hypr.land/configuring/core/environment-variables/.

## Hyprland session variables (not set)

`HYPRLAND_TRACE`, `HYPRLAND_NO_RT`, `HYPRLAND_NO_SD_NOTIFY`,
`HYPRLAND_NO_SD_VARS`, and `HYPRLAND_CONFIG` are deliberately absent.
Add them only for debugging or overrides. This session runs under
UWSM/systemd (see `modules/desktop/hyprland.nix`); the `HYPRLAND_NO_SD_*`
vars would break `graphical-session.target` integration. They enable
verbose logging / disable realtime priority / sd_notify / systemd+D-Bus
variable management respectively. `HYPRLAND_CONFIG` is redundant —
Hyprland already loads this file by default.

## Aquamarine (renderer)

- `AQ_DRM_DEVICES = /dev/dri/intel-igpu:/dev/dri/nvidia-dgpu` — primary
  renderer first: the Intel iGPU renders the desktop (battery life,
  matches PRIME offload in `modules/desktop/nvidia.nix`); the NVIDIA dGPU
  stays available for offload and external monitors wired to it. Uses the
  stable udev symlinks from `services.udev.extraRules` because
  `/dev/dri/card*` numbers change across boots and by-path names contain
  colons, which clash with the `:` separator used here.
- Workarounds (none are set; enable only for the stated issue):
  `AQ_FORCE_LINEAR_BLIT` (multi-GPU linear modifiers / NVIDIA),
  `AQ_MGPU_NO_EXPLICIT`
  (multi-GPU explicit fences), `AQ_NO_MODIFIERS` (DRM modifiers),
  `AQ_NO_KMS_REQUIREMENT` (headless/vGPU only — not applicable, this
  machine has real outputs), `AQ_NO_ATOMIC` (disables atomic modesetting,
  heavily not recommended).

## Cursor, Qt, GTK, backends

- Cursor: `XCURSOR_SIZE 24`, `HYPRCURSOR_SIZE 24` active;
  `XCURSOR_THEME` / `HYPRCURSOR_THEME` unset (theme must be installed and
  user-readable; see hyprcursor page).
- Qt: `QT_QPA_PLATFORMTHEME qt6ct`, `QT_AUTO_SCREEN_SCALE_FACTOR 1`,
  `QT_WAYLAND_DISABLE_WINDOWDECORATION 1`.
- GTK: `GTK_THEME` unset — set manually to avoid tools like lxappearance.
- Backends: `GDK_BACKEND wayland,x11,*`, `QT_QPA_PLATFORM wayland;xcb`,
  `SDL_VIDEODRIVER wayland` (revert to `x11` for old-SDL games),
  `CLUTTER_BACKEND wayland`.
