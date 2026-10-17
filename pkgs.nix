# See docs/packages.md.
{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    neovim
    wget
    git

    git-lfs

    rustup
    gcc
    gnumake

    nushell
    kitty
    starship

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
    github-cli

    aria2 # cmd: aria2c

    libreoffice

    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.toofan.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
