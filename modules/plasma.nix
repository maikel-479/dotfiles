{ ... }:
{
  # Enable the KDE Plasma Desktop Environment.
  services = {
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;
    xserver = {
      enable = true;
      # Configure keymap in X11 (also used by SDDM; Plasma on Wayland uses its own
      # layout setting: System Settings -> Keyboard -> Layouts).
      xkb = {
        layout = "us";
        variant = "";
        options = "lv3:ralt_switch";
      };
    };
  };
}
