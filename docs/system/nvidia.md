# NVIDIA (RTX 5050 Laptop + Intel Raptor Lake iGPU)

Source: `modules/desktop/nvidia.nix`. Refs: NixOS wiki "Nvidia" (enable,
PRIME offload, Wayland), wiki "Hyprland" (UWSM), wiki multi-GPU
(`AQ_DRM_DEVICES`, see `docs/hypr/env.md`). Bus IDs measured on this
machine; `PCI:@::` decimal format and option names verified against the
`flake.lock` nixpkgs pin.

Without this module the dGPU runs on Nouveau, which can't drive Hyprland
on this card: SDDM accepts the password, hands off to the compositor, and
the machine freezes. KWin (Plasma) tolerates Nouveau — that's why Plasma
boots fine.

## Drivers

Proprietary stack (`services.xserver.videoDrivers = [ modesetting
nvidia ]`). Nouveau is the default when graphics are enabled but isn't
viable for Hyprland here. Offload mode needs both entries: without
`modesetting` X would sit on NVIDIA permanently, keeping the dGPU
powered.

`hardware.nvidia.open = true` — open kernel modules, required for RTX 50
(Blackwell); the closed default doesn't support it.
`modesetting.enable = true` — hard Wayland requirement; without it the
NVIDIA DRM device never initialises for compositors.

## PRIME offload (only mode that applies)

Sync/reverse-sync are X11-only and do nothing under Wayland. The iGPU
renders the desktop; the dGPU sleeps until asked. `offload.enable = true`
+ `enableOffloadCmd = true` provides the `nvidia-offload` wrapper
(`__NV_PRIME_RENDER_OFFLOAD` et al.).

PCI: `0000:00:02.0` Intel → `intelBusId "PCI:0@0:2:0"`; `0000:01:00.0`
NVIDIA → `nvidiaBusId "PCI:1@0:0:0"`.

## Wayland helpers

- `NIXOS_OZONE_WL = 1` — Electron apps use Wayland under Hyprland (wiki
  Hyprland troubleshooting).
- `services.udev.extraRules` provides stable `/dev/dri/intel-igpu`
  (`0000:00:02.0`) and `/dev/dri/nvidia-dgpu` (`0000:01:00.0`) for
  `AQ_DRM_DEVICES`: `/dev/dri/card*` numbers are reassigned across boots
  and by-path names contain colons, which clash with the `:` separator.
  Verify with `ls -l /dev/dri/intel-igpu /dev/dri/nvidia-dgpu`.
