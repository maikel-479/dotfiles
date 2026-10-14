# See docs/system/desktop.md (Hyprland section).
{ pkgs, inputs, ... }:
{
  services.displayManager.sddm.enable = true;
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };
  environment.systemPackages = with pkgs; [
    grim
    hyprcursor
    hypridle
    hyprlock
    hyprsunset
    qt6.qtdeclarative
    slurp
    matugen
    hyprlauncher
    gamescope
    playerctl
    brightnessctl
    inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
