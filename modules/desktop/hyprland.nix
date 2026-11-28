{ pkgs, inputs, ... }:
{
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

  systemd.user.targets.graphical-session.unitConfig.Wants = [
    "xdg-desktop-portal.service"
  ];
}
