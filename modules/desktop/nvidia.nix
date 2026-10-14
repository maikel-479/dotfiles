# NVIDIA RTX 5050 Laptop (Blackwell) alongside the Intel Raptor Lake iGPU.
#
# Without this module the NVIDIA card runs on Nouveau, which cannot
# drive a Hyprland session on this card: SDDM accepts the password,
# hands off to the compositor, and the machine freezes. KWin
# (Plasma) tolerates Nouveau, which is why Plasma boots fine.
#
# Sources: NixOS wiki "Nvidia" (enabling, PRIME offload mode, Wayland
# requirements) and NixOS wiki "Hyprland" (UWSM launch). Bus IDs were
# measured on this machine; the "PCI:@::" decimal format and every
# option name below were verified against the nixpkgs pin in
# flake.lock, not copied from memory.
{
  # Proprietary driver. Nouveau is the default whenever graphics are
  # enabled, but it is not viable for Hyprland on this card.
  services.xserver.videoDrivers = [
    # iGPU driver. Offload mode needs both entries: without
    # "modesetting" the X server would sit on NVIDIA permanently
    # and keep the dGPU powered at all times.
    "modesetting"
    "nvidia"
  ];

  hardware.nvidia = {
    # Open kernel modules. Required for RTX 50 (Blackwell): the
    # closed proprietary modules do not support it, and the null
    # default would select them.
    open = true;

    # Kernel mode setting. A hard requirement for Wayland; without
    # it the NVIDIA DRM device never initialises for compositors.
    modesetting.enable = true;

    prime = {
      # PRIME sync and reverse sync are X11-only and do nothing
      # under Wayland, so offload is the only PRIME mode that
      # applies to a Hyprland session. The iGPU renders the
      # desktop; the dGPU sleeps until asked.
      offload = {
        enable = true;
        # Provides the `nvidia-offload` wrapper (sets
        # __NV_PRIME_RENDER_OFFLOAD and friends) for running a
        # program on the dGPU.
        enableOffloadCmd = true;
      };

      # PCI addresses measured on this machine: 0000:00:02.0 is
      # Intel, 0000:01:00.0 is NVIDIA. Written as
      # PCI:<bus>@<domain>:<device>:<func>, each number decimal.
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };

  # Electron apps default to X11; this makes them use Wayland under
  # Hyprland. From the NixOS wiki Hyprland troubleshooting section.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Stable DRM symlinks for Hyprland's AQ_DRM_DEVICES (see
  # https://wiki.hypr.land/configuring/extra/multi-gpu/ and
  # config/hypr/config/env.lua). /dev/dri/card* numbers are reassigned
  # across boots, and the by-path names contain colons, which clash with
  # AQ_DRM_DEVICES' ':' separator -- so neither is usable directly.
  # Provides /dev/dri/intel-igpu (0000:00:02.0) and
  # /dev/dri/nvidia-dgpu (0000:01:00.0). Verify after rebuilding with:
  #   ls -l /dev/dri/intel-igpu /dev/dri/nvidia-dgpu
  services.udev.extraRules = ''
    KERNEL=="card*", KERNELS=="0000:00:02.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/intel-igpu"
    KERNEL=="card*", KERNELS=="0000:01:00.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/nvidia-dgpu"
  '';
}
