# See docs/packages.md.
{
  pkgs,
  inputs,
  lib,
  ...
}:
let
  # GUI apps defer to a system install: each profile binary is a launcher
  # that execs the host's copy when one exists (i.e. what `which` would
  # find in a standard system bin dir) and the Nix copy otherwise. The
  # Nix package is still built into the store — it is the fallback the
  # launcher decides about at run time, so the decision is never baked
  # into the evaluation.
  #
  # Only the FHS/NixOS system bins are scanned, not the Home Manager
  # profile: a shim that scanned its own directory would find itself and
  # exec itself forever. Per-user dirs (`/etc/profiles/per-user`) are
  # deliberately not scanned either. CLI tools are not wrapped: a distro
  # already shipping them usually means an *older* copy, and there the
  # Nix version should win.
  deferToSystem =
    let
      makeLauncher =
        bin: name:
        pkgs.writeShellScriptBin name ''
          for dir in /run/current-system/sw/bin /usr/local/bin /usr/bin /bin; do
            if [ -x "$dir/${name}" ]; then
              exec "$dir/${name}" "$@"
            fi
          done
          exec ${bin}/bin/${name} "$@"
        '';
    in
    pkg:
    pkgs.buildEnv {
      name = "${lib.getName pkg}-deferred";
      paths = map (makeLauncher (lib.getBin pkg)) (
        builtins.attrNames (builtins.readDir "${lib.getBin pkg}/bin")
      );
    };
in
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
    # No `gcc` with `clang` (home/modules/zed.nix) in the same profile:
    # both wrappers ship bin/cc and bin/c++, and two providers of the
    # same binary name fail the merged profile env (buildEnv collision).
    # clang is the user-level compiler (CC/CXX in home/home.nix);
    # GNU-specific builds pull gcc from their project dev shells.
    gnumake

    nushell

    # Deferred terminals/GUI apps: host copy wins, Nix copy as fallback.
    (deferToSystem kitty)
    (deferToSystem ghostty)
    (deferToSystem rio)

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
    starship
    uv
    uv-sort
    paper-mono
    man-pages
    man-pages-posix

    aria2 # cmd: aria2c
    cloudflare-warp

    (deferToSystem vlc)
    (deferToSystem mpv)
    ffmpeg
    wl-clipboard
    ollama
    fabric-ai

    appimage-run

    (deferToSystem libreoffice)
    (deferToSystem appflowy)
    # gnome-boxes
    (deferToSystem inputs.helium-flake.packages.${pkgs.stdenv.hostPlatform.system}.default)

    inputs.toofan.packages.${pkgs.stdenv.hostPlatform.system}.default
    (deferToSystem inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default)
  ];

  # Deliberately absent (NixOS-only or desktop-session-coupled; they are
  # still available on the `main` branch):
  # - qt6Packages.qtstyleplugin-kvantum, darkly: Qt style plumbing wired
  #   through the Plasma NixOS module; nothing on Qt reads them here.
  # - nix-ld (and its alsa-lib/stdenv.cc.cc.lib shims): the setting is a
  #   NixOS program module and cannot be driven from a user profile.
  # - the Hyprland stack (hyprlock, hypridle, hyprsunset, hyprlauncher,
  #   quickshell, gamescope, playerctl, brightnessctl, grim, slurp): needs
  #   a Wayland session and NixOS desktop wiring (see modules/desktop/ on
  #   `main`).
  # - herdr: background-service CLI tied to the herd service manager.
  # - lan-mouse_git: comes from main's Chaotic Nyx overlay, not in nixpkgs.
  # - lmstudio, lmstudio-bionic: `deferToSystem` reads each package's bin at
  #   eval time, which would force the 1 GB AppImage download here; use a
  #   system install instead.
  # - gcc: conflicts with clang in the merged profile (see above).
}
