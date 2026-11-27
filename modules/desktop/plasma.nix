# See docs/system/desktop.md (Plasma section).
{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  services = {
    # SDDM (the display manager) lives in modules/desktop/noctalia.nix.
    # Plasma stays enabled as a selectable session at the login screen.
    desktopManager.plasma6.enable = true;
    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
        options = "lv3:ralt_switch";
      };
    };
  };

  # Darkly Qt application style (https://github.com/Bali10050/Darkly),
  # built from the darkly flake input: nixpkgs no longer ships darkly-qt5
  # (removed for outdated KF5 deps) and its `darkly` is Qt6-only, while
  # upstream provides both darkly-qt5 and darkly-qt6. Select Darkly in
  # System Settings > Colors, Application Style, and Window Decorations.
  qt.enable = true;
  # "kde" (not the README's "qt5ct") so Qt apps follow Plasma's System
  # Settings, where Darkly is selected; also matches stylix's detection.
  qt.platformTheme = "kde";

  # stylix picks a recommended style per platform and, on KDE, that is
  # "breeze" (stylix/modules/qt/nixos.nix: recommendedStyle.kde). The
  # NixOS qt module turns `qt.style` into QT_STYLE_OVERRIDE, and that env
  # var takes precedence over Plasma's Application Style setting, so the
  # widget style would stay Breeze no matter what System Settings says.
  # Clearing it in both module systems lets Plasma drive the selection,
  # which is the whole point of platformTheme = "kde" above.
  qt.style = lib.mkForce null;
  # Home Manager's qt.style is a submodule and rejects null outright; an
  # empty attribute set is not enough either, because its `name` has a
  # default. Nulling just `name` is what actually satisfies stylix's
  # guard in modules/qt/hm.nix:
  #   style = lib.mkIf (config.qt.style ? name) config.qt.style.name;
  # so the conditional is false and no QT_STYLE_OVERRIDE is emitted.
  home-manager.users.maikel.qt.style = lib.mkForce { name = null; };

  # darkly-qt5 is deliberately not installed. It builds against Qt
  # 5.15.16 and drops darkly5.so into sw/lib/qt-5.15.16/plugins/styles,
  # while this system's Qt5 is 5.15.19, so Qt5 apps never load it. It
  # also pulls the whole Qt5 + gstreamer/fftw tree in for no benefit.
  environment.systemPackages = [
    inputs.darkly.packages.${pkgs.stdenv.hostPlatform.system}.darkly-qt6
  ];
}
