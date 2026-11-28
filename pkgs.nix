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
    ghostty
    inputs.rio.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Kvantum manager and themes. The attribute is `qtstyleplugin-kvantum`
    # under `qt6Packages`; a bare `kvantum` does not exist in nixpkgs and
    # fails evaluation with "undefined variable 'kvantum'".
    qt6Packages.qtstyleplugin-kvantum

    bat
    chafa
    croc
    fd
    delta #NOTE: essential for git diffs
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

    aria2 # cmd: aria2c
    ani-cli

    vlc
    mpv
    ffmpeg
    wl-clipboard

    # Runtime libs for prebuilt/non-Nix binaries (e.g. zeron via nix-ld)
    alsa-lib
    stdenv.cc.cc.lib

    # AppImage launcher. Provides an FHS environment (fontconfig, X11,
    # GTK, etc.) so prebuilt AppImages work on NixOS. Run with:
    #   appimage-run ./path/to/app.AppImage
    appimage-run

    libreoffice
    appflowy
    # gnome-boxes
    helium

    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.toofan.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
