{ pkgs, ... }:
{
  # OO7 provides org.freedesktop.secrets (Secret Service) for desktop apps.
  # This is DE-agnostic (Hyprland/wlroots), and can also be used on Plasma
  # instead of KWallet when KWallet is not the active provider.
  services.oo7.enable = true;

  # CLI for inspecting/managing Secret Service items.
  environment.systemPackages = [ pkgs.oo7 ];
}
