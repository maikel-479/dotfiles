{ pkgs, inputs, ... }:
let
  tangled-src = pkgs.fetchzip {
    url = "https://tangled.org/tangled.org/core/archive/274c3ea428357658d91e23b704404ae72c7b169a.tar.gz";
    hash = "sha256-V2T6NM2nCobjuDZEaYgb3DuLrvEArYEs3B9V1g4PEpg=";
  };
in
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
    # Upstream sets -Zcrate-attr=recursion_limit="256" through a nightly-only
    # rustc wrapper; set the attribute directly so stable rustc can build it.
    # The vendored tangled-sdk needs it too: its generated async request bodies
    # overflow rustc's default query-depth limit. The cargo setup hook unpacks
    # the vendored deps into the build tree during postUnpack, before postPatch.
    ((callPackage (tangled-src + "/nix/pkgs/cli.nix") { }).overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        sed -i '1i #![recursion_limit = "1024"]' cli/src/main.rs cli/src/lib.rs
        sdk=$(find "$NIX_BUILD_TOP" -path '*tangled-sdk-*/src/lib.rs' -print -quit)
        if [ -z "$sdk" ]; then
          echo "error: tangled-sdk source not found in vendor dir" >&2
          exit 1
        fi
        find "$NIX_BUILD_TOP" -path '*tangled-sdk-*/src/lib.rs' \
          -exec sed -i '1i #![recursion_limit = "1024"]' {} +
      '';
    }))
  ];
}
