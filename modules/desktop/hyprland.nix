# Hyprland session alongside Plasma; pick one in SDDM.
#
# `inputs` must be declared here (not just in configuration.nix) because
# NixOS filters module arguments by each module's own signature. The value
# comes from `specialArgs` in flake.nix.
{ pkgs, inputs, ... }:
{
  services.displayManager.sddm.enable = true;
  programs.hyprland = {
    enable = true;
    # Recommended launch method: runs the session under systemd via
    # UWSM. Per the NixOS wiki "Hyprland" installation section.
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
    # Per https://wiki.hypr.land/configuring/extra/performance/: gamescope
    # fixes most Wayland/Hyprland issues with games, especially Proton ones.
    gamescope
    # Referenced by the media/brightness keybinds in config/hypr/config/bind.lua.
    playerctl
    brightnessctl
    # From flake inputs (upstream, tracks HEAD; nixpkgs' quickshell lags).
    inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
