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
    wget
    git

    # Required on PATH for the above flake to evaluate: see the
    # GIT_LFS_SKIP_SMUDGE note in configuration.nix.
    git-lfs

    # Build toolchain
    rustup
    gcc
    gnumake

    # Shell and terminal
    nushell
    kitty
    starship

    # CLI tools
    bat
    fd
    delta
    ripgrep
    jq
    eza
    tree
    fzf
    zoxide
    atuin
    yazi
    yaziPlugins.git
    fastfetch

    # Downloading
    aria2

    # From flake inputs (Zen Browser comes from its Home Manager
    # module instead -- see modules/zen-browser.nix)
    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
