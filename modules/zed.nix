# Zed editor and its Nix language support.
#
# This is a NixOS module that also feeds Home Manager through
# `home-manager.users.maikel`, which merges with home.nix.
{ pkgs, ... }:
let
  # Absolute path to the repository checkout. A relative path does
  # not work here. Nix reads the module from a copy of this source in
  # the store, so a relative path would resolve inside /nix/store and
  # the link would point at the store instead of the checkout. Update
  # this if the repository moves.
  repository = "/home/maikel/.config/system";
in
{
  # Nix language servers and formatters. Zed calls these for
  # Nix files, so they live here, not in pkgs.nix.
  users.users.maikel.packages = with pkgs; [
    github-copilot-cli
    nixd
    nil
    nixfmt
    python315FreeThreading
  ];

  home-manager.users.maikel.xdg.configFile = {
    # Managed copy. The file is a link into /nix/store and is
    # read-only. Edit config/zed/settings.json in this repository
    # and run home-manager switch to apply it.
    #
    # The read-only link is deliberate. Zed rewrites this file
    # from its own settings editor, which drops every comment.
    # Keeping the copy in the store stops that rewrite and
    # restores the file on every activation.
    "zed/settings.json".source = ../config/zed/settings.json;

    # Out-of-store link to the repository. Edit the file in place
    # and save. No activation is needed. Zed never rewrites the
    # keymap file, so no content is lost.
    #
    # Home Manager has a helper for this, but it is reachable only
    # from inside a Home Manager module. This is a NixOS module, so
    # the helper is inlined here.
    "zed/keymap.json".source =
      pkgs.runCommandLocal "zed-keymap-symlink" { }
        "ln -s ${pkgs.lib.escapeShellArg "${repository}/config/zed/keymap.json"} $out";
  };
}
