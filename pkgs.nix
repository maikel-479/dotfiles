{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    neovim
    wget
    git

    git-lfs

    jujutsu
    jj-starship
    jjui

    rustup
    gcc
    gnumake

    nushell
    kitty
    ghostty
    rio

    lan-mouse_git
    ntfs3g

    qt6Packages.qtstyleplugin-kvantum

    bat
    btop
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
    man-pages
    man-pages-posix

    aria2
    cloudflare-warp

    vlc
    mpv
    ffmpeg
    wl-clipboard
    ollama
    lmstudio
    lmstudio-bionic
    fabric-ai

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
