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

  # Home Manager ships config.lib.file.mkOutOfStoreSymlink for this,
  # but it is reachable only from inside a Home Manager module. This
  # is a NixOS module, so the one-liner is inlined here: a store path
  # whose content is a symlink to a file outside the store, which
  # activation then links into place instead of copying.
  linkOutOfStore =
    name: path:
    pkgs.runCommandLocal name { } "ln -s ${pkgs.lib.escapeShellArg "${repository}/${path}"} $out";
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
    # Live link to the repository. Zed can write this file, so the
    # theme toggle and the settings editor work; their changes land
    # here as ordinary edits. Review with git diff and commit.
    #
    # Cost, accepted deliberately: the first save from Zed's editor
    # rewrites this file and drops every comment in it. The rationale
    # that must survive lives in this module, not in settings.json.
    "zed/settings.json".source = linkOutOfStore "zed-settings-symlink" "config/zed/settings.json";

    # Live link to the repository. Edit in place and save; no
    # activation needed. Zed never rewrites the keymap file, so its
    # comments are safe here.
    "zed/keymap.json".source = linkOutOfStore "zed-keymap-symlink" "config/zed/keymap.json";
  };
}
