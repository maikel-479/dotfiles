# See docs/system/desktop.md (Hyprland section).
{ pkgs, inputs, ... }:
{
  # SDDM (the display manager) lives in modules/desktop/noctalia.nix.
  # Hyprland stays enabled as a selectable session at the login screen.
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

  # See docs/troubleshooting.md (desktop portal).
  # Hyprland can run outside a display-manager session, in which case
  # nothing ever activates graphical-session.target. The portal unit
  # declares Requisite=graphical-session.target and fails with
  # 'dependency' while the target is inactive, which leaves Zed unable to
  # open files.
  #
  # graphical-session.target itself carries RefuseManualStart=yes, so it
  # cannot be started by name. NixOS ships
  # nixos-fake-graphical-session.target (BindsTo=graphical-session.target)
  # for exactly this case: a BindsTo dependency is a start request, not a
  # manual one, so it activates the real target.
  # config/hypr/config/auto.lua starts it on session start.
  #
  # The portal unit has no [Install] section, so nothing links it into a
  # .wants/ directory and it never starts on its own. Wants= supplies that
  # missing request.
  systemd.user.targets.graphical-session.unitConfig.Wants = [
    "xdg-desktop-portal.service"
  ];
}
