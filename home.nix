# Home Manager configuration for maikel.
#
# This is imported by the NixOS module in flake.nix:
#   home-manager.users.maikel = import ./home.nix;
#
# Scope: dotfiles and session state only.
#
# Deliberately NOT used for packages. environment.systemPackages in
# pkgs.nix covers those, because if this file fails to build or activate,
# anything in home.packages disappears and you lose your shell.
#
# `useGlobalPkgs = true` (set in flake.nix) makes `pkgs` below the same
# nixpkgs instance the system uses, so there is no version skew between
# the two profiles.
#
# `config` is used below for Home Manager's out-of-store helper. That
# helper is reachable here because this file is a Home Manager module;
# NixOS modules (like modules/zed.nix) cannot use it and inline the
# equivalent instead.
{ config, ... }:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "maikel";
  home.homeDirectory = "/home/maikel";

  # Do not change this unless you have read the Home Manager release notes:
  # it records the release this config was written against, so that upstream
  # can keep option semantics stable across releases.
  home.stateVersion = "26.05";

  # No home.packages here on purpose -- see the note at the top of this file.
  # Fonts are installed system-wide via fonts.packages in configuration.nix,
  # since terminal emulators and editors run outside the Home Manager profile.

  # Dotfiles are managed with home.file. Files land in the Nix store and are
  # symlinked into place, so never edit them in place -- edit the source and
  # rebuild, or the next activation will clobber your change.
  home.file = {
    # ".config/nvim" = {
    #   source = ./files/nvim;
    # };
  };

  # Hyprland reads its configuration live and reloads it on save, so its
  # config directory is a live link into this repository, not a store
  # copy: edit and save, no rebuild. (The NixOS module in
  # modules/desktop/hyprland.nix installs and launches Hyprland; this
  # only owns its config files. No Home Manager Hyprland module is
  # enabled on purpose: its systemd integration conflicts with the
  # UWSM launch the system module uses.)
  #
  # The path is absolute on purpose. Nix reads this file from a copy
  # in the store, so a relative path would resolve inside /nix/store
  # and the link would point at the store instead of the checkout.
  # Update it if the repository moves. Seed: the files below were
  # imported from the default config Hyprland generated on first run.
  xdg.configFile."hypr".source =
    config.lib.file.mkOutOfStoreSymlink "/home/maikel/.config/system/config/hypr";

  # Shell setup lives in modules/command/, sources in config/.

  # Exported into the session environment. Note that this only reaches
  # processes started from a login session; for `sudo` or system services,
  # use environment.variables in configuration.nix instead.
  home.sessionVariables = {
    EDITOR = "zed";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
