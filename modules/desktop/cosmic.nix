{ lib, ... }:
{
  # COSMIC desktop environment (Wayland) with its own greeter.
  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

  # Only one display manager can run; cosmic-greeter replaces SDDM.
  services.displayManager.sddm.enable = lib.mkForce false;

  # Unlock oo7 with the login password (the oo7 module only wires pam_oo7
  # for the `login` PAM service, not the greeter's).
  security.pam.services.cosmic-greeter.oo7.enable = true;

  # Uncomment to skip the greeter and log straight into the default session.
  # services.displayManager.autoLogin = {
  #   enable = true;
  #   user = "maikel";
  # };

  # COSMIC's own scheduler (recommended by the NixOS wiki).
  services.system76-scheduler.enable = true;

  # Lets background clients own the Wayland clipboard (clipboard managers,
  # rapid paste macros). Side effect: every window can read the clipboard.
  environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = 1;
}
