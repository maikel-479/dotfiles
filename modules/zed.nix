# Zed editor and its Nix language support.
#
# This is a NixOS module that also feeds Home Manager through
# `home-manager.users.maikel`, which merges with home.nix.
{ pkgs, ... }:
{
  # Nix language servers and formatters. Zed calls these for
  # Nix files, so they live here with the editor, not in pkgs.nix.
  users.users.maikel.packages = with pkgs; [
    nixd
    python315FreeThreading
    nil
    nixfmt
  ];

  # Zed rewrites these files on settings changes in the UI, but they
  # are links into /nix/store: never edit them in place. Edit
  # files/zed instead. The next activation restores the managed copy.
  home-manager.users.maikel.xdg.configFile = {
    "zed/settings.json".source = ../files/zed/settings.json;
    "zed/keymap.json".source = ../files/zed/keymap.json;
  };
}
