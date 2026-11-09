# See docs/system/desktop.md (Noctalia section).
{
  inputs,
  pkgs,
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
    # display-manager session (so the greeter lists it), and configures
    # xdg-desktop-portal-umbriel for screen sharing.
    umbriel.enable = true;

    # Umbriel starts Xwayland lazily from PATH for X11 applications.
    # programs.hyprland.xwayland already turns this on today, but the
    # session should not depend on Hyprland staying enabled.
    xwayland.enable = true;
  };

  # Noctalia Greeter on greetd replaces SDDM (dropped from plasma.nix
  # and hyprland.nix in the same commit: exactly one display manager may
  # be enabled). The nixpkgs module installs the package, enables
  # greetd + polkit + AccountsService, and points greetd at
  # `noctalia-greeter-session`.
  services.displayManager.noctalia-greeter = {
    enable = true;
    # Match the stylix cursor (modules/stylix.nix) so the login screen
    # looks like the desktop.
    cursorTheme = {
      package = pkgs.bibata-cursors-translucent;
      name = "Bibata_Ghost";
    };
    settings = {
      cursor.size = 24;
      keyboard.layout = "us";
      # Preselect Umbriel at startup (SDDM behaved the same way via its
      # defaultSession = "plasma" default). Value is the desktop entry
      # `Name=`. Remove to fall back to the greeter's remembered
      # `[session].last` from sync.toml.
      session.default = "Umbriel";
    };
  };

  # Session discovery for the greeter. greetd runs without
  # XDG_DATA_DIRS (NixOS exports the aggregated session dirs only
  # through /etc/set-environment, which the greeter's service
  # environment never reads), so sessions are found under
  # /run/current-system/sw/share. Hyprland and Umbriel land there via
  # their own modules; Plasma's split-out sessions derivation does not,
  # and without it the greeter lists no Plasma session at all.
  environment.systemPackages = [
    pkgs.kdePackages.plasma-workspace.sessions
    # The greeter runs X11 sessions through `startx`; without xinit the
    # (now listed) "Plasma (X11)" entry fails with "startx not found".
    pkgs.xinit
  ];
}
