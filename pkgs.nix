# See docs/packages.md.
{ pkgs, inputs, ... }:
{
  # Everything runs from the Home Manager profile. There is no system
  # package list on this branch: a non-NixOS machine has no
  # environment.systemPackages, only home.packages.
  home.packages = with pkgs; [
    # Recovery set: restores shell and editor access if activation fails.
    neovim
    wget
    git
    git-lfs

    rustup
    gcc
    gnumake

    nushell
    kitty
    ghostty

    bat
    chafa
    fd
    delta
    ripgrep
    jq
    eza
    tree
    fzf
    entr
    zoxide
    atuin
    yazi
    yaziPlugins.git
    fastfetch
    github-cli
    tmux
    starship
    uv
    uv-sort

    aria2 # cmd: aria2c
    ani-cli

    vlc
    mpv
    ffmpeg

    libreoffice
    appflowy
    # gnome-boxes
    helium

    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.toofan.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Deliberately absent (NixOS-only or desktop-session-coupled; they are
  # still available on the `main` branch):
  # - qt6Packages.qtstyleplugin-kvantum, darkly: Qt style plumbing wired
  #   through the Plasma NixOS module; nothing on Qt reads them here.
  # - nix-ld: shims /lib64 for prebuilt Linux binaries; the setting is a
  #   NixOS program module and cannot be driven from a user profile.
  # - the Hyprland stack (hyprlock, hypridle, hyprsunset, hyprlauncher,
  #   quickshell, gamescope, playerctl, brightnessctl, grim, slurp): needs
  #   a Wayland session and NixOS desktop wiring (see modules/desktop/ on
  #   `main`).
  # - herdr: background-service CLI tied to the herd service manager.
}
