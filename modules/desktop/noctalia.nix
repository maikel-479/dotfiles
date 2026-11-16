# See docs/system/desktop.md (Noctalia section).
{
  inputs,
  ...
}:
{
  imports = [
    # Noctalia shell and Umbriel compositor modules from their flakes.
    # Both internally disable the (older) nixpkgs modules of the same
    # name, so only these provide the options below.
    inputs.noctalia.nixosModules.default
    inputs.umbriel.nixosModules.default
  ];

  programs = {
    # Noctalia shell, installed system-wide so it is on PATH for
    # Umbriel's autostart and its `spawn noctalia ...` keybinds. Shell
    # settings are left to the shell's own UI (~/.config/noctalia), not
    # managed here. The systemd user service is off: Umbriel starts the
    # shell itself via autostart (home.nix), which keeps it scoped to the
    # Umbriel session instead of every graphical session.
    noctalia = {
      enable = true;
      # NetworkManager, Bluetooth, UPower, and a power profile service
      # for the shell's wifi/bt/battery/power widgets. NetworkManager
      # (configuration.nix) and Bluetooth (below) are already enabled;
      # this adds UPower and power-profiles-daemon.
      recommendedServices.enable = true;
    };

    # Umbriel compositor: installs the package, registers the
    # display-manager session (so the login screen lists it), and
    # configures xdg-desktop-portal-umbriel for screen sharing.
    umbriel.enable = true;

    # Umbriel starts Xwayland lazily from PATH for X11 applications.
    # programs.hyprland.xwayland already turns this on today, but the
    # session should not depend on Hyprland staying enabled.
    xwayland.enable = true;
  };

  # SDDM is the display manager. It replaced the Noctalia Greeter on
  # greetd (which had replaced SDDM earlier: exactly one display manager
  # may be enabled). The greeter is kept explicitly disabled so the
  # intent survives refactors; its module gates greetd + polkit +
  # AccountsService on `enable`, so this also keeps greetd off.
  services.displayManager.noctalia-greeter.enable = false;

  services.displayManager.sddm.enable = true;

  # Preselect Umbriel at startup (the greeter did the same via
  # `settings.session.default`; SDDM's old default was plasma).
  # Value is the desktop entry basename: umbriel.desktop.
  services.displayManager.defaultSession = "umbriel";

  # Session discovery: unlike the greeter (which ran without
  # XDG_DATA_DIRS and needed `plasma-workspace.sessions` + `xinit` in
  # systemPackages), SDDM lists sessions from `services.displayManager.
  # sessionPackages`, which the Plasma, Hyprland and Umbriel modules
  # populate themselves. No extra packages needed here.
}
