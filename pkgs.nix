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

    aria2

    libreoffice

    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
