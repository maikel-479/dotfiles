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

  # Disable GNOME Keyring PAM hooks.
  security.pam.services.login.enableGnomeKeyring = lib.mkForce false;
  security.pam.services.sddm.enableGnomeKeyring = lib.mkForce false;
  security.pam.services.greetd.enableGnomeKeyring = lib.mkForce false;

  # CLI for inspecting/managing Secret Service items.
  environment.systemPackages = [ pkgs.oo7 ];
}
