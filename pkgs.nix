# Packages available to every user, root, and system services.
# These land in /run/current-system/sw/bin, so they stay available even if
# Home Manager fails to build or activate.
#
# `inputs` must be declared here (not just in configuration.nix) because
# NixOS filters module arguments by each module's own signature. The value
# comes from `specialArgs` in flake.nix.
#
# Rule of thumb for this single-user machine: keep everything here rather
# than splitting it between users.users.maikel.packages and home.packages.
# Use Home Manager for dotfiles and session state instead.
{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Recovery set -- never move these out of the system profile.
    neovim
    git
    wget

    # Required by the host to evaluate this flake: one of Zed's cargo git
    # dependencies (livekit-rust-sdks) tracks .wav files via Git LFS, so
    # `git fetch` fails without this filter on PATH.
    git-lfs

    # Build toolchain
    rustup
    gcc
    gnumake

    # Shell and terminal
    nushell
    kitty
    delta

    # Downloading
    aria2

    # From flake inputs
    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
