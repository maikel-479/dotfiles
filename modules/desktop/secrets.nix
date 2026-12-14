{ lib, pkgs, ... }:
{
  # OO7 provides org.freedesktop.secrets (Secret Service) for desktop apps.
  # DE/WM-agnostic: Hyprland, Plasma, Sway, etc. should use this provider.
  services.oo7.enable = true;

  # Disable other Secret Service providers so OO7 owns org.freedesktop.secrets.
  services.gnome.gnome-keyring.enable = lib.mkForce false;
  services.passSecretService.enable = lib.mkForce false;

  # Disable KWallet PAM unlock (replaced by OO7).
  security.pam.services.login.kwallet.enable = lib.mkForce false;
  security.pam.services.sddm.kwallet.enable = lib.mkForce false;
  security.pam.services.greetd.kwallet.enable = lib.mkForce false;
  # Plasma's own PAM service (session/screen locker) still loaded pam_kwallet5.
  security.pam.services.kde.kwallet.enable = lib.mkForce false;

  # KDE ships kde-portals.conf with Secret=kwallet, so sandboxed apps still
  # reached KWallet even though OO7 owns org.freedesktop.secrets. Keep KDE's
  # other portal choices and point only the Secret interface at OO7.
  xdg.portal.config.kde = {
    default = "kde";
    "org.freedesktop.impl.portal.Settings" = "kde;gtk";
    "org.freedesktop.impl.portal.Secret" = "oo7-portal";
    "org.freedesktop.impl.portal.Notification" = "plasmanotify";
  };

  # Disable GNOME Keyring PAM hooks.
  security.pam.services.login.enableGnomeKeyring = lib.mkForce false;
  security.pam.services.sddm.enableGnomeKeyring = lib.mkForce false;
  security.pam.services.greetd.enableGnomeKeyring = lib.mkForce false;

  # CLI for inspecting/managing Secret Service items.
  environment.systemPackages = [ pkgs.oo7 ];
}
