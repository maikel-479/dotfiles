# See docs/system/apps.md (Zed section).
{ pkgs, ... }:
let
  repository = "/home/maikel/.config/system";

  linkOutOfStore =
    name: path:
    pkgs.runCommandLocal name { } "ln -s ${pkgs.lib.escapeShellArg "${repository}/${path}"} $out";
in
{
  users.users.maikel.packages = with pkgs; [
    github-copilot-cli
    nixd
    nil
    nixfmt
    python315FreeThreading
    lua-language-server
    clang
    clang-tools # provides clangd, clang-format, etc.
    gcc
    gdb
    cmake
    ninja
  ];

  home-manager.users.maikel.xdg.configFile = {
    "zed/settings.json".source = linkOutOfStore "zed-settings-symlink" "config/zed/settings.json";

    "zed/keymap.json".source = linkOutOfStore "zed-keymap-symlink" "config/zed/keymap.json";
  };
}
