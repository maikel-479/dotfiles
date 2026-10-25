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

    # Kvantum manager and themes. The attribute is `qtstyleplugin-kvantum`
    # under `qt6Packages`; a bare `kvantum` does not exist in nixpkgs and
    # fails evaluation with "undefined variable 'kvantum'".
    qt6Packages.qtstyleplugin-kvantum

    bat
    chafa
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
    tmux
    herdr
    uv
    uv-sort

    # AI agents
    mistral-vibe

    aria2 # cmd: aria2c
    vlc

    libreoffice
    appflowy

    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.toofan.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
