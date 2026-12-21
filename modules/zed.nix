{ config, pkgs, ... }:
let
  repository = "/home/maikel/.config/system";
  live = path: config.home-manager.users.maikel.lib.file.mkOutOfStoreSymlink "${repository}/${path}";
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
    clang-tools
    gcc
    gdb
    cmake
    ninja
  ];

  programs.nix-ld.libraries = with pkgs; [ ncurses ];

  environment.variables = {
    MANPAGER = "sh -c 'col -bx | zeditor -'";
  };

  home-manager.users.maikel.xdg.configFile = {
    "zed/settings.json".source = live "config/zed/settings.json";
    "zed/keymap.json".source = live "config/zed/keymap.json";
  };
}
