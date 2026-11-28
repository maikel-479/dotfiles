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
    ghostty
    inputs.rio.packages.${pkgs.stdenv.hostPlatform.system}.default

    qt6Packages.qtstyleplugin-kvantum

    bat
    chafa
    croc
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
    herdr
    uv
    uv-sort
    paper-mono

    aria2
    ani-cli

    vlc
    mpv
    ffmpeg
    wl-clipboard

    alsa-lib
    stdenv.cc.cc.lib

    appimage-run

    libreoffice
    appflowy
    helium

    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.toofan.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
